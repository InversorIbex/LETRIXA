# INTEGRACIÓN NUEVOS IDIOMAS — Neerlandés · Indonesio · Turco · Polaco

> Plan operativo para ejecutar mañana. Estado de partida: 2026-06-22.
> Códigos a añadir: `nl` (Países Bajos), `id` (Indonesia), `tr` (Turquía), `pl` (Polonia).
> Referencias: el alta de **italiano** (`it`) ya hecha sirve de plantilla exacta.
> Ver también `docs/idiomas_nordicos_evaluacion.md` (sistema alfabeto-JSON).

---

## 0. PRE-FLIGHT — arreglar ANTES de tocar código

Estos puntos vienen de auditar los diccionarios subidos. Sin esto, fallará.

| # | Problema | Acción |
|---|----------|--------|
| 0.1 | `Indonesian_words.json` con **I mayúscula** (assets Android son case-sensitive) | Renombrar a `indonesian_words.json` (todo minúsculas) |
| 0.2 | **`polish_words.json` no existe** en `assets/dictionary/` | Subir el diccionario polaco (MAYÚSCULAS, NFC, con Ą Ć Ę Ł Ń Ó Ś Ź Ż) |
| 0.3 | Turco contiene letras NO turcas (`Ä Å É Î Ñ Û Ý`) y `Q W X` | Limpiar diccionario (script §6) |
| 0.4 | Neerlandés tiene `Ø` y ligadura `Ĳ` | Limpiar/normalizar (script §6); `Ĳ`→`IJ` o descartar |
| 0.5 | Indonesio tiene basura `Þ Α Η Τ` (griegas) | Limpiar (script §6) |
| 0.6 | Todos: posibles nombres propios / ruido (`AAA`, `AARON`…) | Filtrado opcional de calidad (script §6) |

> Todos los diccionarios subidos **ya están en MAYÚSCULAS** y con longitud mínima 3 (✓ coincide con `GameConfig.minWordLength`). No hace falta recasing.

---

## 1. ⚠️ CASO TURCO — la "i turca" (leer antes de empezar con `tr`)

El turco tiene **dos íes**:
- minúscula `i` (con punto) → MAYÚSCULA **`İ`** (con punto)
- minúscula `ı` (sin punto) → MAYÚSCULA **`I`** (sin punto)

`String.toUpperCase()` de Dart usa reglas **invariantes**, no turcas: `'i'.toUpperCase() == 'I'` (¡incorrecto en turco!). El diccionario subido ya viene en mayúsculas (tiene `İ` 504 palabras y `I` 32.080), así que el riesgo NO está en cargar el diccionario, sino en cualquier **round-trip** `toLowerCase()/toUpperCase()` en el flujo de juego.

**Auditar estos puntos para turco:**
- `DictionaryService.initializeLanguage`: `w.toString().toUpperCase()` al cargar — es **idempotente** sobre texto ya mayúsculo (OK), pero confirmar que el JSON no trae minúsculas sueltas.
- `DictionaryService.isValidWord`: `word.toUpperCase()` antes de comparar. Si `word` se construye a partir de las **celdas del tablero** (que vienen del `LetterDistribution`, ya en mayúsculas `İ`/`I`), entonces `toUpperCase()` es idempotente y **casa bien**. El problema aparecería sólo si en algún punto se hace `.toLowerCase()`.
- `game_service.dart` / `bot_engine.dart`: buscar `toLowerCase(` y `toUpperCase(`. El solver del bot compara contra el diccionario; debe usar exactamente los chars del tablero sin recasing locale-dependiente.

**Estrategia recomendada (mínima fricción):** tratar `İ` e `I` como **letras distintas** del tablero (ya lo son a nivel de char). NO convertir a minúsculas en ningún punto del pipeline de validación turco. Mantener tablero, selección y diccionario todos en mayúsculas exactas. Añadir un **test** que valide una palabra con `İ` y otra con `I` en un tablero turco.

> Si en el futuro se quiere casing correcto turco, habría que pasar `locale: 'tr'` a operaciones de caso, pero Dart `toUpperCase()` no acepta locale → requeriría tabla manual `i↔İ`, `ı↔I`. **No hace falta para v1** si mantenemos todo en mayúsculas.

---

## 2. DISTRIBUCIONES DE LETRAS (`LetterDistribution` en `utils/constants.dart`)

Punto de partida; afinar con corpus tras los tests de cobertura (§7).

```dart
// Neerlandés (A–Z; sin acentos en juego)
static const Map<String, int> _nl = {
  'E': 18, 'N': 10, 'A': 7, 'T': 7, 'I': 6, 'R': 6, 'O': 6, 'D': 6,
  'S': 4, 'L': 4, 'G': 3, 'V': 3, 'H': 2, 'K': 2, 'M': 2, 'U': 2,
  'B': 2, 'P': 2, 'W': 2, 'J': 1, 'Z': 1, 'C': 1, 'F': 1, 'Q': 1,
  'X': 1, 'Y': 1,
};

// Indonesio (A–Z puro; sin Q/X salvo préstamos raros)
static const Map<String, int> _id = {
  'A': 19, 'N': 9, 'E': 8, 'I': 7, 'T': 5, 'R': 5, 'K': 5, 'S': 4,
  'M': 4, 'U': 4, 'G': 4, 'D': 4, 'P': 3, 'L': 3, 'B': 3, 'H': 3,
  'O': 3, 'Y': 1, 'J': 1, 'C': 1, 'W': 1, 'F': 1, 'V': 1, 'Z': 1,
};

// Turco (29 letras: A B C Ç D E F G Ğ H I İ J K L M N O Ö P R S Ş T U Ü V Y Z; sin Q W X)
// OJO: I (sin punto) e İ (con punto) son letras SEPARADAS.
static const Map<String, int> _tr = {
  'A': 12, 'E': 9, 'İ': 9, 'N': 7, 'R': 7, 'L': 6, 'I': 5, 'K': 5,
  'D': 5, 'M': 4, 'Y': 3, 'U': 3, 'T': 3, 'S': 3, 'B': 3, 'O': 3,
  'Ü': 2, 'Ş': 2, 'Z': 2, 'G': 1, 'Ç': 1, 'H': 1, 'Ğ': 1, 'V': 1,
  'C': 1, 'Ö': 1, 'P': 1, 'F': 1, 'J': 1,
};

// Polaco (+Ą Ć Ę Ł Ń Ó Ś Ź Ż; sin Q V X)
static const Map<String, int> _pl = {
  'A': 9, 'I': 8, 'O': 8, 'E': 8, 'Z': 6, 'N': 6, 'R': 5, 'W': 5,
  'S': 4, 'T': 4, 'C': 4, 'Y': 4, 'K': 4, 'D': 3, 'P': 3, 'M': 3,
  'U': 3, 'J': 2, 'L': 2, 'Ł': 2, 'B': 2, 'G': 1, 'H': 1, 'F': 1,
  'Ą': 1, 'Ę': 1, 'Ó': 1, 'Ś': 1, 'Ć': 1, 'Ń': 1, 'Ż': 1, 'Ź': 1,
};
```

Y añadir los casos en `getLettersForLanguage`:
```dart
case GameLanguage.nl: return _nl;
case GameLanguage.id: return _id;
case GameLanguage.tr: return _tr;
case GameLanguage.pl: return _pl;
```

---

## 3. CHECKLIST DE CÓDIGO (por cada idioma; idéntico a `it`)

Marcar ✓ por idioma: **nl / id / tr / pl**

### 3.1 `lib/models/game_room.dart` — enum `GameLanguage`
- [ ] Añadir el valor del enum **al final** (tras `ptPT`). *(Verificar antes que nadie persiste `GameLanguage.index`: `grep -rn "\.index" lib | grep -i language`. La persistencia usa `localeCode`, así que debería ser seguro.)*
- [ ] `displayName`: `'Nederlands'` / `'Bahasa Indonesia'` / `'Türkçe'` / `'Polski'`
- [ ] `flag`: 🇳🇱 / 🇮🇩 / 🇹🇷 / 🇵🇱
- [ ] `localeCode`: `'nl'` / `'id'` / `'tr'` / `'pl'`
- [ ] `dictionaryName`: `'dutch'` / `'indonesian'` / `'turkish'` / `'polish'`
- [ ] `fromLocale` (case `'nl'/'id'/'tr'/'pl'`)
- [ ] `toLocale` (`const Locale('nl')`, etc.)
- [ ] getter `localeCode` (2º bloque) y `_languageToString` (bloque duplicado)
- [ ] `_languageFromString` (case `'nl'/'id'/'tr'/'pl'`)

### 3.2 `lib/services/dictionary_service.dart`
- [ ] `assetPath`: `assets/dictionary/{dutch,indonesian,turkish,polish}_words.json`
- [ ] `_languageToString`
- [ ] `_getMinimalDictionary` (diccionario mínimo por idioma)
- [ ] **Subir `_dictionaryVersion`** a `'6.0'` (fuerza recarga de caché)

### 3.3 `lib/utils/constants.dart`
- [ ] `_nl/_id/_tr/_pl` + casos en `getLettersForLanguage` (§2)

### 3.4 `lib/main.dart`
- [ ] `Locale('nl'), Locale('id'), Locale('tr'), Locale('pl')` en `supportedLocales`
  *(el `localeResolutionCallback` es genérico, no se toca)*

### 3.5 Los 6 `switch` exhaustivos restantes
- [ ] `providers/game_provider.dart` → `_languageToString`
- [ ] `screens/profile_screen.dart` → `_getLanguageColor` (un color por idioma)
- [ ] `services/mascot_service.dart` → `_getCountryMood` → **`return null`** (no hay assets LETRI de estos países)
- [ ] `services/word_definition_service.dart` → `getGenericDefinition`
      ("Woord van de dag" / "Kata hari ini" / "Günün kelimesi" / "Słowo dnia")
- [ ] `utils/bot_names.dart` → `_base` (+ bloque de nombres o fallback EN)
- [ ] `utils/bot_phrases.dart` → `_base` (+ bloques o fallback EN)
- [ ] `utils/bot_taunts.dart` → `_base` (+ bloques o fallback EN)

### 3.6 Traducción UI — `lib/l10n/app_{nl,id,tr,pl}.json`
- [ ] Clonar `app_es.json`, traducir las **759 claves**, conservando placeholders `{code} {size} {time} {name} {score} {wins} {losses} {rate} {link}`.
- [ ] Validar paridad de claves con el script §6.

### 3.7 Contenido de bots (opcional pero recomendado para "traducción completa")
- [ ] Bloques `'nl'/'id'/'tr'/'pl'` en `bot_names`, `bot_phrases`, `bot_taunts`.
      Si se omiten, `_base` debe seguir devolviendo el código y caer a `'en'` (ya lo hace).

### 3.8 Assets
- [ ] Diccionarios en `assets/dictionary/` (ya globbed por directorio → no tocar `pubspec.yaml`).
- [ ] Confirmar nombre `indonesian_words.json` en minúsculas (§0.1).

---

## 4. BACKEND / BASE DE DATOS

1. **`game_rooms.language` CHECK constraint** (deuda P0): para permitir **salas multijugador y duelos** en nl/id/tr/pl hay que una migración que amplíe (o elimine) el CHECK. **Reto diario y práctica NO se ven afectados** (son locales). Si v1 sólo habilita práctica + reto diario en estos idiomas, se puede posponer; pero conviene hacerla ya para no bloquear duelos.
   ```sql
   -- migración 028_languages_nl_id_tr_pl.sql (borrador)
   ALTER TABLE game_rooms DROP CONSTRAINT IF EXISTS game_rooms_language_check;
   ALTER TABLE game_rooms ADD CONSTRAINT game_rooms_language_check
     CHECK (language IN ('es','en_US','en_GB','fr','de','it','pt_BR','pt_PT',
                         'nl','id','tr','pl'));
   ```
2. **Rankings**: `ranking_global` / `public_players.language` particionan por `language` automáticamente → cada idioma nuevo tendrá su clasificación sin migración extra.
3. **Edge functions**: ninguna cambia (reciben `lang` como string).

---

## 5. SELECTOR DE IDIOMA "MOLÓN" (rediseño de Perfil → Cambiar idioma)

> Hoy `language_selection_screen.dart` itera `GameLanguage.values` y pinta una lista.
> Con 12 idiomas conviene un selector más vistoso. Diseño propuesto (sin romper datos):

**Componente:** `ModalBottomSheet` a pantalla casi completa, tema neón (teal/lime/purple).

```
┌─────────────────────────────────────┐
│   Elige tu idioma            ✕       │
│  ┌───────────────────────────────┐  │
│  │ 🔍  Buscar idioma...          │  │   ← filtro en vivo
│  └───────────────────────────────┘  │
│                                     │
│  ┌──────────────┐ ┌──────────────┐ │
│  │ 🌐  Español   │ │ 🌐  English   │ │   ← multi-región: GLOBO
│  │ varias regiones│ │ US · UK     │ │
│  └──────────────┘ └──────────────┘ │
│  ┌──────────────┐ ┌──────────────┐ │
│  │ 🇮🇹 Italiano  │ │ 🇫🇷 Français  │ │
│  └──────────────┘ └──────────────┘ │
│  ┌──────────────┐ ┌──────────────┐ │
│  │ 🇳🇱 Nederlands│ │ 🇹🇷 Türkçe ✓  │ │   ← seleccionado: borde
│  └──────────────┘ └──────────────┘ │     accent + check + escala
│  ┌──────────────┐ ┌──────────────┐ │
│  │ 🇵🇱 Polski    │ │ 🇮🇩 Bahasa…   │ │
│  └──────────────┘ └──────────────┘ │
│                                     │
│  ¿Falta tu idioma?  → Pídelo        │   ← capta demanda (log)
└─────────────────────────────────────┘
```

**Especificación:**
- **Grid 2 columnas** de tarjetas. Cada tarjeta: bandera grande (emoji o asset), **endónimo** (`Nederlands`, `Polski`, `Türkçe`, `Bahasa Indonesia`), subtítulo opcional.
- **Multi-región** (Español, Português, English): en vez de una bandera nacional, **icono globo 🌐** + "varias regiones" (resuelve el roce del argentino/brasileño sin prometer idiomas inexistentes). En/Pt ya tienen variantes US/GB y BR/PT → mostrarlas como sub-chips.
- **Buscador** que filtra por endónimo y por nombre en el idioma actual.
- **Animaciones:** entrada escalonada (stagger fade+scale), `HapticService.light()` al tocar, escala 1.0→1.04 + borde `AppColors.accent` en la tarjeta activa.
- **"¿Falta tu idioma? Pídelo"**: abre un campo/acción que registra la petición (tabla `language_requests` o evento) → sirve para priorizar próximos idiomas. Convierte la limitación en señal de producto.
- **Sin cambios de modelo destructivos:** sólo se añade un getter `nativeName` (endónimo) al enum y, opcionalmente, un flag `isMultiRegion`. La selección sigue guardando `localeCode` como hoy.

**Nuevos campos sugeridos en `GameLanguage`:**
```dart
String get nativeName { /* 'Nederlands','Polski','Türkçe','Bahasa Indonesia', ... */ }
bool get isMultiRegion => this == es || this == enUS || this == enGB
                       || this == ptBR || this == ptPT;
```

> Implementar el selector es **independiente** del alta de idiomas: se puede hacer antes o después. Recomendado: primero dar de alta los idiomas (que el `GameLanguage.values` ya los tenga) y luego el selector los muestra solos.

---

## 6. SCRIPTS LISTOS (limpieza + validación)

### 6.1 Limpieza de diccionarios (ejecutar desde `boogle-app/`)
```python
# clean_dicts.py — filtra a los alfabetos válidos por idioma
import json
ALLOWED = {
  'dutch':      set('ABCDEFGHIJKLMNOPQRSTUVWXYZ'),
  'indonesian': set('ABCDEFGHIJKLMNOPQRSTUVWXYZ'),
  'turkish':    set('ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ'),   # 29 letras, sin Q W X
  'polish':     set('AĄBCĆDEĘFGHIJKLŁMNŃOÓPRSŚTUWYZŹŻ'),# sin Q V X
}
for lang, allowed in ALLOWED.items():
    p = f'assets/dictionary/{lang}_words.json'
    try:
        d = json.load(open(p, encoding='utf-8'))
    except FileNotFoundError:
        print('FALTA', p); continue
    kept = [w for w in d if 3 <= len(w) and set(w) <= allowed]
    print(f'{lang}: {len(d)} -> {len(kept)}  (eliminadas {len(d)-len(kept)})')
    json.dump(sorted(set(kept)), open(p,'w',encoding='utf-8'), ensure_ascii=False)
```
> Renombrar antes `Indonesian_words.json` → `indonesian_words.json`.
> Para neerlandés, si quieres conservar palabras con `Ĳ`, reemplaza `Ĳ`→`IJ` antes de filtrar.

### 6.2 Validar paridad de claves de cada traducción
```python
import json
es = set(json.load(open('lib/l10n/app_es.json',encoding='utf-8')))
for code in ['nl','id','tr','pl']:
    t = set(json.load(open(f'lib/l10n/app_{code}.json',encoding='utf-8')))
    print(code, 'faltan:', es-t, '| sobran:', t-es)
```

---

## 7. TESTING Y PUBLICACIÓN (por idioma)

1. (Windows, SDK Flutter sano) `flutter gen-l10n` && `flutter analyze`.
2. Paridad de claves (script §6.2) = vacío.
3. **Cobertura de letras**: generar ~1.000 tableros del idioma y comprobar que toda letra del diccionario es alcanzable (especialmente Ł/Ą… en polaco e İ/I en turco).
4. Smoke test en dispositivo:
   - UI traducida en toda la app.
   - Tablero genera letras del idioma (incl. especiales).
   - Validación de palabras OK (turco: probar palabra con `İ` y palabra con `I`).
   - Reto diario, práctica, bots (hablan o caen a EN).
5. Si se habilitan **salas/duelos** → aplicar primero la migración §4.1.
6. Store listing (opcional): traducir ficha en `store_listing/`.

---

## 8. ORDEN, RIESGO Y ESTIMACIÓN

| Orden | Idioma | Riesgo | Notas clave | Esfuerzo código* |
|-------|--------|--------|-------------|------------------|
| 1 | **Indonesio** | Bajo | Renombrar fichero (§0.1); A–Z puro | ~1–1,5 h |
| 2 | **Neerlandés** | Bajo | Limpiar Ø/Ĳ; casi A–Z | ~1–1,5 h |
| 3 | **Polaco** | Medio | **Subir diccionario** (§0.2); 9 letras extra | ~2–3 h |
| 4 | **Turco** | **Medio-alto** | Limpiar alfabeto (§0.3) + **i turca** (§1) | ~3–4 h |
| — | Selector "molón" | Medio | Independiente; §5 | ~3–5 h |

\* No incluye **traducir 759 claves ×4** ni conseguir/limpiar diccionarios, que es lo que domina el calendario real.

**Recomendación de arranque mañana:** Indonesio (rápido, valida el flujo) → Neerlandés → Polaco → Turco. El selector, después de tener los 12 idiomas en el enum. Antes de Polaco/Turco, valorar el refactor `assets/alphabets/*.json` (ver doc nórdicos) para no acumular casos especiales en el `switch`.
