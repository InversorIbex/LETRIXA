# Evaluación: añadir Sueco / Noruego / Danés + sistema de "alfabeto por idioma"

> Estado: **solo evaluación + diseño**. No se activa ningún idioma nórdico todavía.
> Fecha: 2026-06-22.

## 1. Resumen

Añadir sueco (`sv`), noruego (`nb`) y danés (`da`) es **viable** y encaja en la
arquitectura actual, pero NO es "gratis" como añadir italiano, porque introducen
**letras que el resto de idiomas no tienen**:

| Idioma  | Letras extra sobre A–Z              |
|---------|-------------------------------------|
| Sueco   | `Å Ä Ö`                             |
| Noruego | `Æ Ø Å`                             |
| Danés   | `Æ Ø Å` (igual que noruego)         |

Esto afecta a **tres** sitios, no solo al diccionario:

1. **Distribución de letras del tablero** (`LetterDistribution` en `constants.dart`)
   → hay que incluir las letras especiales con su frecuencia, o nunca saldrán en
   el tablero y muchas palabras serán imposibles.
2. **Generación de palabras / validación** (`game_service.dart`, `bot_engine.dart`)
   → ya trabajan con `String` en mayúsculas; `toUpperCase()` en Dart maneja bien
   `å→Å`, `ø→Ø`, `æ→Æ`. **Riesgo bajo**, pero hay que verificar el diccionario
   fuente (que venga en minúsculas/Unicode NFC consistente).
3. **Render del tablero** (tipografía Poppins) → Poppins **sí** incluye los
   glifos latinos extendidos `Å Ä Ö Æ Ø`, así que se ven bien.

Italiano fue trivial precisamente porque su alfabeto es un **subconjunto** de A–Z
(de hecho quita J K W X Y). Los nórdicos van en la dirección contraria.

## 2. Evaluación de tu idea del "JSON con el abecedario de cada idioma"

**Recomendación: SÍ, pero con matices.** La idea es buena y resuelve un problema
real (hoy las distribuciones están *hardcodeadas* en `constants.dart`). Pero lo
que de verdad necesita el juego no es "el abecedario", es la **distribución de
frecuencias** (cuántas fichas de cada letra hay en la bolsa). El abecedario sin
frecuencias no basta para generar tableros jugables.

Por eso el JSON debe guardar **frecuencias**, y el abecedario se deduce de las
claves. Propuesta de esquema (`assets/alphabets/<code>.json`):

```jsonc
// assets/alphabets/sv.json
{
  "code": "sv",
  "name": "Svenska",
  "letters": {
    "A": 9, "B": 2, "C": 1, "D": 5, "E": 10, "F": 2, "G": 3, "H": 2,
    "I": 5, "J": 1, "K": 3, "L": 5, "M": 3, "N": 8, "O": 6, "P": 2,
    "R": 8, "S": 7, "T": 8, "U": 3, "V": 2, "Y": 1,
    "Å": 2, "Ä": 2, "Ö": 1
    // sin Q, W, X, Z (rarísimas en sueco nativo)
  }
}
```

Ventajas frente al `switch` actual:
- Añadir un idioma = soltar un JSON + un diccionario, sin tocar Dart.
- Las frecuencias quedan auditables y editables sin recompilar lógica.
- Se puede versionar igual que los diccionarios (`dictionary_version`).

Inconveniente: hay que migrar `LetterDistribution.getLettersForLanguage()` para
que lea de assets (async + caché), igual que ya hace `DictionaryService`. Es un
refactor controlado, NO urgente. Mientras tanto el `switch` sigue funcionando.

### Plan de migración sugerido (cuando se decida activar nórdicos)
1. Crear `assets/alphabets/{es,en,fr,de,it,pt,sv,nb,da}.json` con las
   distribuciones actuales + las nuevas. (Las actuales se copian tal cual desde
   `constants.dart` para no cambiar el comportamiento de los idiomas vivos.)
2. Añadir `AlphabetService` (espejo de `DictionaryService`): carga, cachea en
   `SharedPreferences`, versión.
3. `LetterDistribution.getLettersForLanguage()` pasa a delegar en
   `AlphabetService`, con el `switch` actual como *fallback* si falla la carga.
4. Tests: generar 1000 tableros por idioma y comprobar que toda letra del
   diccionario es alcanzable.

## 3. Checklist concreto para activar UN idioma nórdico (p. ej. sueco)

Mismos puntos que se tocaron para italiano, **más** los específicos de letras:

- [ ] `assets/dictionary/swedish_words.json` (palabras en MAYÚSCULA, Unicode NFC).
- [ ] `GameLanguage.sv` en el enum (`game_room.dart`): `displayName` "Svenska",
      `flag` 🇸🇪, `localeCode` "sv", `dictionaryName` "swedish", `fromLocale`,
      `toLocale`, `_languageToString`/`_languageFromString`.
- [ ] `DictionaryService`: `assetPath`, `_languageToString`, diccionario mínimo.
- [ ] **`LetterDistribution._sv`** con `Å Ä Ö` incluidas + caso en el switch.
- [ ] `main.dart`: `Locale('sv')` en `supportedLocales`.
- [ ] Las 10 ubicaciones con `switch (GameLanguage)` (color de perfil, mascota,
      definiciones, bots…). Para la mascota no hay `LETRI_SWEDEN.webp` → `null`
      (fallback genérico), igual que se hizo con italiano.
- [ ] `lib/l10n/app_sv.json` traducido (759 claves).
- [ ] Bots: bloques `'sv'` en `bot_names`/`bot_phrases`/`bot_taunts` (o cae a EN).
- [ ] **Verificar `toUpperCase()`** sobre las letras especiales en el flujo de
      validación y en el solver del bot (poda por prefijo incluida).
- [ ] **DB**: el `CHECK` de `game_rooms.language` (multijugador) debe aceptar el
      nuevo código — ver deuda técnica P0 en `CLAUDE.md`.

## 4. Recomendación final

- **Italiano**: ya integrado (subconjunto de A–Z, sin riesgos). ✅
- **Nórdicos**: hacerlos **de uno en uno**, empezando por **sueco** como piloto,
  y **antes** migrar a `assets/alphabets/*.json` para no acumular más casos en el
  `switch`. El cuello de botella real no es el código (1–2 h por idioma) sino
  conseguir **buenos diccionarios** `sv/nb/da` (cobertura + sin nombres propios)
  y **traducir 759 claves** por idioma.
- El abecedario danés y noruego comparten `Æ Ø Å`, así que su `LetterDistribution`
  será casi idéntica; se pueden afinar frecuencias con corpus, pero copiar una de
  la otra como punto de partida es razonable.
