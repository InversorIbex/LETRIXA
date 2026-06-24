# SIGUIENTE SESIÓN — Selector molón · Bots multilingües · Mascotas · Avatares

> Estado: 12 idiomas ya integrados (es, en_US, en_GB, fr, de, it, pt_BR, pt_PT, nl, id, tr, pl).
> Diccionarios + distribuciones + traducciones (759 claves ×idioma) hechos. Migración 028 lista (pendiente `supabase db push`).
> Este doc = lo que queda para mañana. Fecha base: 2026-06-22.

Tareas:
1. Selector de idioma "molón"
2. Bots que hablen en nl / id / pl (it ya hecho; tr recomendado) + más frases en TODOS los idiomas
3. Prompts GROK para mascotas Letri por país (it, nl, id, tr, pl)
4. Avatares: cuántos y prompts GROK para generar más

---

## 1. SELECTOR DE IDIOMA "MOLÓN"

Diseño completo (con mockup ASCII) ya está en `docs/INTEGRACION_NUEVOS_IDIOMAS.md §5`. Resumen de implementación:

**Archivos:**
- `lib/models/game_room.dart`: añadir dos getters al enum `GameLanguage`:
  ```dart
  String get nativeName {
    switch (this) {
      case GameLanguage.es:   return 'Español';
      case GameLanguage.enUS: return 'English (US)';
      case GameLanguage.enGB: return 'English (UK)';
      case GameLanguage.fr:   return 'Français';
      case GameLanguage.de:   return 'Deutsch';
      case GameLanguage.it:   return 'Italiano';
      case GameLanguage.ptBR: return 'Português (BR)';
      case GameLanguage.ptPT: return 'Português (PT)';
      case GameLanguage.nl:   return 'Nederlands';
      case GameLanguage.id:   return 'Bahasa Indonesia';
      case GameLanguage.tr:   return 'Türkçe';
      case GameLanguage.pl:   return 'Polski';
    }
  }
  bool get isMultiRegion =>
      this == GameLanguage.es || this == GameLanguage.enUS ||
      this == GameLanguage.enGB || this == GameLanguage.ptBR ||
      this == GameLanguage.ptPT;
  ```
- Nuevo widget `lib/widgets/language_picker_sheet.dart` (modal bottom-sheet).
- Reemplazar el cuerpo de `lib/screens/language_selection_screen.dart` y el acceso desde Perfil → "Cambiar idioma" para abrir el sheet.

**Especificación del widget (tema neón teal/lime/purple, fondo `AppColors.background`):**
- `showModalBottomSheet` con `isScrollControlled: true`, altura ~85%, esquinas redondeadas grandes, handle arriba.
- Cabecera: título "Elige tu idioma" + botón ✕.
- **Buscador** (TextField con icono 🔍) que filtra por `displayName` y `nativeName` en vivo.
- **GridView 2 columnas** de tarjetas (`GameLanguage.values`). Cada tarjeta:
  - Para multi-región (`isMultiRegion`): icono **globo 🌐** grande + texto "varias regiones" (en/pt muestran sub-chips US/UK, BR/PT). Resuelve el roce del argentino/brasileño sin prometer idiomas inexistentes.
  - Resto: `flag` grande + `nativeName`.
  - Seleccionada: borde `AppColors.accent`, check, escala 1.0→1.04, `HapticService.light()`.
- Animación de entrada escalonada (stagger fade+scale, ~250 ms).
- Pie: botón outline **"¿Falta tu idioma? Pídelo"** → por ahora abrir un diálogo simple que registre la petición (SharedPreferences `requested_languages` o, mejor, INSERT en una tabla `language_requests` vía edge function). Sirve para priorizar próximos idiomas.
- Al elegir: setear `authProvider.language` (igual que hoy) y cerrar.

**Estimación:** ~3–5 h. Independiente del resto; los 12 idiomas ya salen solos porque el grid itera `GameLanguage.values`.

---

## 2. BOTS MULTILINGÜES + MÁS FRASES

### 2.1 Estado actual
- Contenido propio de bots: `es, en, fr, de, it, pt`.
- `nl, id, tr, pl` → hoy `_base()` devuelve `'en'` (hablan inglés).
- **Italiano YA está hecho** (no hace falta tocarlo). Pendientes reales: **nl, id, pl** (los que pediste) **y tr** (recomendado para no dejarlo en inglés).

### 2.2 Qué tocar (3 ficheros)
En cada uno, cambiar el `_base()` para que `nl/id/pl/tr` devuelvan su propio código (en vez de `'en'`), y añadir el bloque de datos correspondiente:

- **`lib/utils/bot_names.dart`** → mapa `_names`: añadir claves `'nl' 'id' 'pl' 'tr'` con los **17 nombres** de bot cada una (ids: `bot_easy_1..5`, `bot_medium_1..5`, `bot_hard_1..4`, `bot_expert_1..3`). Muchos nombres son propios (Poe, Goethe, Twain, Jane, Lexar, Narrus, Versaria) y se mantienen; localizar solo los descriptivos (Garabato→Krabbel/Coretan/Bazgroł/Karalama, El Tejedor→De Wever/Sang Penenun/Tkacz/Dokumacı, La Musa→De Muze/Sang Muse/Muza/İlham Perisi, etc.).
- **`lib/utils/bot_phrases.dart`** → añadir claves `'nl' 'id' 'pl' 'tr'` en los 6 mapas:
  - `_genericRound`, `_genericWin`, `_genericLose` (por `BotLevel`: easy/medium/hard/expert).
  - `_round`, `_win`, `_lose` (por bot id).
- **`lib/utils/bot_taunts.dart`** → añadir `'nl' 'id' 'pl' 'tr'` en `_genericByLevel` y en `_byLang` (3 frases por bot).

> Plantilla: copiar la estructura del bloque `'it'` (ya hecho) y traducir. Mantener el tono de cada personaje (Poe=corvo/lúgubre, El Aleph=Borges/infinito, Lord Quill=aristócrata, Versaria=rima, el experto 1=Dante "Lasciate ogne speranza").

### 2.3 "Más frases en TODOS los idiomas" (menos repetitivo)
Hoy cada bot tiene **2 frases** por situación (round/win/lose) y **3** taunts. Subir a:
- `_round` / `_win` / `_lose`: de **2 → 4** por bot.
- `_byLang` (taunts): de **3 → 5** por bot.
- Genéricas por nivel: de **2 → 3**.

Esto aplica a los 10 idiomas con contenido (es, en, fr, de, it, pt, nl, id, tr, pl). Es trabajo de redacción; hacerlo idioma por idioma. Sugerencia de orden: primero **es/en** (más jugados) para ampliar variedad, luego el resto.

> Verificación tras tocar: `_base` exhaustivo (ya cubre los 12), y que cada `bot_*` compile. Test: abrir partida vs bot en nl/id/pl/tr y ver frase en su idioma.

---

## 3. PROMPTS GROK — MASCOTAS LETRI POR PAÍS

**Faltan 5 mascotas de país:** Italia (it), Países Bajos (nl), Indonesia (id), Turquía (tr), Polonia (pl).
(Hoy `mascot_service._getCountryMood` devuelve `null` para esos → mascota genérica.)

### 3.1 Estilo a respetar (descripción del personaje existente)
Letri es un personaje **cuadrado/ficha de letra con esquinas redondeadas, color turquesa/teal**, con **ojos grandes de dibujo animado**, sonrisa simple, **contorno negro grueso**, bracitos y piernas cortas. En la variante "país" **sostiene la bandera del país** con una mano (en un palito) y lleva a la **espalda una pila de bloques de letras color crema (A B C D F G H X Y)** tipo mochila, más una pequeña **mochila ocre/mostaza**. Estilo **vector plano de dibujo animado, fondo blanco**, alegre y amigable.

### 3.2 Prompt base (reutilizable — sustituye [PAÍS]/[BANDERA])
```
Flat cartoon vector mascot, thick black outline, friendly and cheerful.
The character is a rounded-square teal/turquoise letter-tile creature with big
cartoon eyes and a simple smile, short arms and legs. On its back it carries a
stack of cream-colored alphabet letter blocks (A B C D F G H) like a backpack,
plus a small mustard-yellow backpack. With one hand it proudly holds a small
[PAÍS] flag on a thin pole ([BANDERA]). Full body, centered, front view, plain
white background, no text, no shadows, bright saturated colors, 1:1 square,
high resolution. Same art style as a children's educational word-game mascot.
```

### 3.3 Banderas por país (rellenar [BANDERA])
- **Italia** → "green-white-red vertical tricolor flag"
- **Países Bajos** → "red-white-blue horizontal tricolor flag"
- **Indonesia** → "red over white horizontal bicolor flag"
- **Turquía** → "red flag with white crescent and star"
- **Polonia** → "white over red horizontal bicolor flag"

> Genera cada una a 1024×1024, fondo blanco o transparente, y exporta a `.webp`.
> Nombres de archivo: `LETRI_ITALY.webp`, `LETRI_NETHERLANDS.webp`, `LETRI_INDONESIA.webp`, `LETRI_TURKEY.webp`, `LETRI_POLAND.webp` en `assets/images/letri/`.

### 3.4 Cableado en código (cuando estén los .webp)
1. `lib/widgets/mascot_widget.dart` — enum `MascotMood`: añadir `italy, netherlands, indonesia, turkey, poland`; y en el `switch` de rutas:
   ```dart
   case MascotMood.italy:       return 'assets/images/letri/LETRI_ITALY.webp';
   case MascotMood.netherlands: return 'assets/images/letri/LETRI_NETHERLANDS.webp';
   case MascotMood.indonesia:   return 'assets/images/letri/LETRI_INDONESIA.webp';
   case MascotMood.turkey:      return 'assets/images/letri/LETRI_TURKEY.webp';
   case MascotMood.poland:      return 'assets/images/letri/LETRI_POLAND.webp';
   ```
2. `lib/services/mascot_service.dart` — `_getCountryMood`: cambiar el bloque que hoy devuelve `null` por:
   ```dart
   case GameLanguage.it: return MascotMood.italy;
   case GameLanguage.nl: return MascotMood.netherlands;
   case GameLanguage.id: return MascotMood.indonesia;
   case GameLanguage.tr: return MascotMood.turkey;
   case GameLanguage.pl: return MascotMood.poland;
   ```
3. `pubspec.yaml`: `assets/images/letri/` ya está globbed por directorio → no hace falta listar los nuevos.

---

## 4. AVATARES — cuántos y cómo generar más

### 4.1 ¿Cuántos son los óptimos?
Hoy hay **10** (`Avatar_1..10.webp`). Para un juego casual está algo justo.
**Recomendación: 20–24** (rejilla limpia de 4 columnas × 5–6 filas). Es decir, **generar 10–14 más**.
- Menos de ~16: parece pobre. Más de ~28: scroll largo y elección por fatiga.
- 24 webp pesan poco (~pocos cientos de KB en total) → no preocupa el tamaño.
- Mantener todos en el **mismo estilo** (insignia neón) para coherencia.

### 4.2 Estilo a respetar (descripción del avatar existente)
Insignia **circular**: fondo **azul marino/morado oscuro**, con **dos arcos de neón** (uno turquesa arriba, otro magenta/rosa abajo) formando un anillo brillante; en el centro, un **icono cartoon glossy** (en el ejemplo, un cerebro rosa con gafas de sol neón turquesa+magenta). Colores vivos, brillo neón, look "gamer". Paleta app: teal `#06B6D4`, lime `#84CC16`, purple `#A855F7`, pink `#EC4899`, fondo `#0F172A`.

### 4.3 Prompt base GROK (sustituye [ICONO])
```
Circular app avatar badge, 1:1, dark navy-purple glossy background inside a
glowing neon ring made of two arcs (teal/cyan on top, magenta/pink on bottom).
Centered subject: [ICONO], glossy cartoon style, vibrant neon lighting, thick
clean highlights, slight reflections. Video-game profile-icon look, no text,
high contrast, 1024x1024, sharp, centered, subject fills ~60% of the circle.
Palette: teal #06B6D4, lime green #84CC16, purple #A855F7, pink #EC4899.
```

### 4.4 Ideas de [ICONO] (palabra/juego de letras; elige ~12)
1. a robot head with neon sunglasses
2. a cool cat wearing headphones
3. a wise owl with glasses holding a letter tile
4. a rocket made of letter blocks
5. a friendly alien holding the letter "A"
6. a trophy with a star
7. a fox with a scarf
8. a panda holding a pencil
9. a crown of golden letters
10. a lightning bolt brain
11. a dragon curled around a letter "Z"
12. a smiling book with eyes
13. a gamepad with neon buttons
14. a wizard hat over an open dictionary
15. a tiger with neon stripes

> Generar 1024×1024, exportar a `.webp`, nombrar `Avatar_11.webp ... Avatar_NN.webp` en `assets/images/avatars/`.

### 4.5 Cableado en código (¡OJO duplicación!)
La lista `_avatars` está **hardcodeada en DOS sitios** y hay que actualizar ambos:
- `lib/screens/avatar_selection_screen.dart` (línea ~19)
- `lib/screens/welcome_screen.dart` (línea ~292)
Añadir las nuevas rutas en ambas listas. (Mejora opcional: extraer la lista a una constante única, p. ej. `AppAssets.avatars`, para no volver a duplicar.)
`pubspec.yaml`: `assets/images/avatars/` ya globbed → no tocar.

---

## CHECKLIST RÁPIDO MAÑANA
- [x] Selector molón: getter `isMultiRegion` en GameLanguage (`nativeName` no hizo falta: `displayName` ya da el nombre nativo) + widget `lib/widgets/language_picker_sheet.dart` (bottom-sheet, buscador en vivo, rejilla 2col con stagger, "pídelo" → `requested_languages` en SharedPreferences). Cableado en perfil (tarjeta idioma actual → sheet) y en `language_selection_screen` (primera instalación). 8 claves l10n añadidas a los 12 JSON. `dart analyze`: sin issues.
- [x] Bots nl/id/pl/tr: `_base` propio + bloques completos en names (17 c/u), phrases (genéricas + por bot en round/win/lose) y taunts (genéricas + byLang 3/bot). `dart analyze lib`: sin issues.
- [x] Ampliar frases (round/win/lose 2→4, taunts byLang 3→5, genéricas 2→3): **LOS 10 IDIOMAS HECHOS** (es, en, it, pt, fr, de, nl, id, tr, pl). Verificación global de conteos OK + `dart analyze lib` sin issues.
- [x] 5 mascotas (it, nl, id, tr, pl) → `.webp` añadidos + cableado MascotMood/_getCountryMood (nombres reales: LETRI_ITALIA/PAISESBAJOS/INDONESIA/TURQUIA/POLONIA).
- [x] Avatares 11–20 → `.webp` añadidos (total 20). Lista extraída a `AppAssets.avatars` (constants.dart) y referenciada en las **3** pantallas (avatar_selection, welcome, profile).
- [x] `supabase db push` (migración 028) APLICADA.
- [ ] `flutter gen-l10n && flutter analyze` (Windows) — pendiente verificación en Windows (en WSL se usó el dart.exe del cache, sin issues).
