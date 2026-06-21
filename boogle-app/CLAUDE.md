# CLAUDE.md — Contexto del Proyecto para Claude Code

## Descripcion del Proyecto

**LETRIXA** es un juego multijugador de busqueda de palabras en tablero (estilo Boggle) para Android. Los jugadores forman palabras conectando letras adyacentes en un tablero de NxN. Soporta tres modos principales: **multijugador en tiempo real**, **practica en solitario** y **reto diario** (estilo Wordle para palabras de 7 letras).

- **Nombre del paquete**: `com.letrixa.app`
- **Version**: 1.2.0+13
- **Plataforma**: Android (iOS desactivado intencionalmente)
- **Publico objetivo**: Jugadores de palabras multijugador, 7 idiomas soportados

---

## Stack Tecnologico

| Tecnologia | Version | Uso |
|---|---|---|
| Flutter | >=3.0.0 <4.0.0 | Framework UI principal |
| Dart | >=3.0.0 | Lenguaje |
| Supabase Flutter | ^2.5.0 | Backend en tiempo real (multiplayer) |
| Provider | ^6.1.1 | Gestion de estado |
| SharedPreferences | ^2.2.2 | Persistencia local (stats, logros, config) |
| Google Fonts | ^6.1.0 | Tipografia (Poppins) |
| AudioPlayers | 6.1.0 | Efectos de sonido |
| Confetti | ^0.7.0 | Animacion de confetti |
| FL Chart | ^0.69.0 | Graficas de estadisticas |
| Mobile Scanner | ^5.2.3 | Escaner QR para salas |
| QR Flutter | ^4.1.0 | Generacion de codigos QR |
| Connectivity Plus | ^6.1.2 | Estado de conexion |
| Flutter Local Notifications | ^17.2.3 | Notificaciones locales |
| Flutter Dotenv | ^5.1.0 | Variables de entorno (.env) |
| Page Transition | ^2.1.0 | Transiciones entre pantallas |
| Share Plus | ^7.2.1 | Compartir resultados |
| Lottie | ^3.0.0 | Animaciones Lottie |
| Permission Handler | ^11.3.1 | Permisos Android |
| UUID | ^4.3.3 | Generacion de IDs |
| Intl | ^0.20.0 | Internacionalizacion |
| Android Gradle Plugin | - | Build Android |
| Gradle Wrapper | 8.x | Build system |

---

## Arquitectura

### Patron General
**No sigue Clean Architecture estricta**. Es una arquitectura simplificada orientada a servicios con Provider para estado reactivo:

```
UI (Screens/Widgets)
       |
  Providers (AuthProvider, GameProvider)    <- Estado reactivo global
       |
  Services (estaticos)                      <- Logica de negocio
       |
  Supabase / SharedPreferences              <- Persistencia
```

### Capas
- **`providers/`**: ChangeNotifier con estado global compartido entre screens
- **`services/`**: Clases con metodos estaticos (sin inyeccion de dependencias)
- **`models/`**: POJOs con `fromJson`/`toJson`
- **`screens/`**: Widgets de pagina completa con logica UI local
- **`widgets/`**: Componentes reutilizables
- **`utils/`**: Constantes, helpers, localizacion

### Convenciones de Estado
- `AuthProvider`: identidad del jugador (nombre, avatar, idioma) persistida en SharedPreferences
- `GameProvider`: estado de sala y partida multijugador conectado a Supabase Realtime
- Estadisticas, logros y configuracion: SOLO en SharedPreferences (local, sin nube)

---

## Estructura del Proyecto

```
boogle-app/
├── lib/
│   ├── main.dart                    # Entry point, MaterialApp, rutas nombradas
│   ├── app_config.dart              # Config Supabase via --dart-define
│   ├── providers/
│   │   ├── auth_provider.dart       # Identidad del jugador (nombre/avatar/idioma)
│   │   └── game_provider.dart       # Estado de sala multiplayer + Supabase Realtime
│   ├── models/
│   │   ├── game_room.dart           # GameRoom + GameLanguage enum (7 idiomas)
│   │   ├── player.dart              # Modelo jugador
│   │   ├── achievement.dart         # Modelo logro
│   │   ├── player_level.dart        # Sistema 15 niveles de jugador
│   │   ├── game_mode.dart           # Enums GameMode, GameDifficulty (sin usar)
│   │   └── tutorial_step.dart       # Pasos del tutorial
│   ├── screens/
│   │   ├── splash_screen.dart       # Inicio: detecta idioma, GDPR, navegacion
│   │   ├── main_screen.dart         # Shell con PageView + bottom nav (5 tabs)
│   │   ├── home_screen.dart         # Pantalla principal con accesos directos
│   │   ├── welcome_screen.dart      # Onboarding: nombre + avatar
│   │   ├── language_selection_screen.dart  # Primera instalacion
│   │   ├── game_screen.dart         # Partida multiplayer en tiempo real
│   │   ├── practice_screen.dart     # Modo practica (classic/infinite/explorer)
│   │   ├── daily_challenge_screen.dart    # Reto diario estilo Wordle
│   │   ├── waiting_room_screen.dart # Sala de espera multiplayer
│   │   ├── create_room_screen.dart  # Crear sala (tamanyo, idioma, QR)
│   │   ├── join_room_screen.dart    # Unirse (codigo o escaner QR)
│   │   ├── results_screen.dart      # Resultados partida multiplayer
│   │   ├── practice_results_screen.dart   # Resultados practica
│   │   ├── achievements_screen.dart # Pantalla de logros
│   │   ├── profile_screen.dart      # Perfil + estadisticas + nivel
│   │   ├── settings_screen.dart     # Ajustes de app
│   │   ├── tutorial_screen.dart     # Tutorial interactivo
│   │   ├── gdpr_consent_screen.dart # Pantalla GDPR
│   │   ├── avatar_selection_screen.dart   # Seleccion de avatar
│   │   ├── about_screen.dart        # Acerca de
│   │   ├── info_screen.dart         # Informacion del juego
│   │   └── ...
│   ├── services/
│   │   ├── game_service.dart        # Generacion tablero, DFS palabras, puntuacion
│   │   ├── dictionary_service.dart  # Carga/cache diccionarios por idioma
│   │   ├── achievement_service.dart # 58 logros, persistencia, notificaciones
│   │   ├── stats_service.dart       # Estadisticas locales completas
│   │   ├── daily_challenge_service.dart   # Logica del reto diario
│   │   ├── audio_service.dart       # Efectos de sonido
│   │   ├── haptic_service.dart      # Retroalimentacion haptica
│   │   ├── notification_service.dart # Notificaciones locales
│   │   ├── settings_service.dart    # Persistencia de ajustes
│   │   ├── gdpr_service.dart        # Consentimiento GDPR
│   │   ├── initialization_service.dart    # Arranque de la app
│   │   ├── mascot_service.dart      # Dialogo/expresion del mascot Letri
│   │   ├── motivational_quotes_service.dart # Frases motivacionales
│   │   ├── reconnection_service.dart      # Reconexion multiplayer
│   │   ├── room_cleanup_service.dart      # Limpieza de salas viejas
│   │   ├── tutorial_service.dart    # Control del tutorial
│   │   └── word_definition_service.dart   # Definiciones de palabras (parcial)
│   ├── widgets/
│   │   ├── app_bottom_bar.dart      # Barra de navegacion inferior (5 tabs)
│   │   ├── avatar_widget.dart       # Widget avatar .webp
│   │   ├── confetti_animation.dart  # Confetti al ganar
│   │   ├── mascot_widget.dart       # Mascota Letri con expresiones
│   │   ├── stats_charts.dart        # Graficas fl_chart
│   │   ├── animated_player_card.dart # Tarjeta jugador animada
│   │   ├── achievement_unlock_dialog.dart # Dialog logro desbloqueado
│   │   └── gdpr_consent_dialog.dart # Dialog GDPR
│   ├── utils/
│   │   ├── constants.dart           # AppColors, GameConfig, LetterDistribution
│   │   ├── app_localizations.dart   # Wrapper para AppLocalizations generado
│   │   ├── locale_helper.dart       # Deteccion idioma dispositivo
│   │   ├── transitions.dart         # Transiciones de pagina
│   │   ├── error_messages.dart      # Mensajes de error
│   │   ├── word_counter.dart        # Contadores de palabras
│   │   ├── daily_phrases.dart       # Frases diarias
│   │   └── motivational_phrases.dart # Frases motivacionales
│   ├── mixins/
│   │   └── achievement_checker_mixin.dart  # Mixin para verificar logros
│   └── l10n/
│       ├── app_es.json              # Espanol
│       ├── app_en_US.json           # Ingles US
│       ├── app_en_GB.json           # Ingles UK
│       ├── app_fr.json              # Frances
│       ├── app_de.json              # Aleman
│       ├── app_pt_BR.json           # Portugues Brasil
│       └── app_pt_PT.json           # Portugues Portugal
├── assets/
│   ├── dictionary/                  # Diccionarios JSON por idioma
│   │   ├── spanish_words.json
│   │   ├── english_words.json
│   │   ├── french_words.json
│   │   ├── german_words.json
│   │   └── portuguese_words.json
│   ├── images/
│   │   ├── avatars/                 # Avatar_1.webp ... Avatar_10.webp
│   │   ├── letri/                   # Mascota Letri (LETRI_*.webp, multiples expresiones)
│   │   └── letrixa_logo.png
│   └── sounds/                      # success.mp3, error.mp3, tap.mp3, celebration.mp3, game_over.mp3, victory.mp3
├── android/
│   ├── app/build.gradle.kts         # applicationId: com.letrixa.app, signed release
│   └── key.properties               # Keystore para release (NO subir a git)
└── pubspec.yaml
```

---

## Features Implementadas

| Feature | Estado | Descripcion |
|---|---|---|
| Splash screen con animaciones | Completado | Fade + scale + deteccion idioma |
| Seleccion de idioma (primera vez) | Completado | 7 idiomas |
| Consentimiento GDPR | Completado | Dialog + pantalla completa |
| Onboarding (nombre + avatar) | Completado | WelcomeScreen |
| Tutorial interactivo | Completado | Pasos guiados |
| Home screen | Completado | Accesos a modos de juego |
| Modo Practica Classic | Completado | Tablero NxN, timer, DFS palabras |
| Modo Practica Infinite | Completado | Sin timer, tableros continuos |
| Modo Practica Explorer | Completado | Con palabras bonus pre-colocadas |
| Modo Multiplayer | Completado | Salas Supabase Realtime, 5 rondas |
| Crear sala (QR + codigo) | Completado | Generacion QR, codigo 6 chars |
| Unirse a sala (QR + codigo) | Completado | Escaner QR o entrada manual |
| Sala de espera | Completado | Realtime, hasta 8 jugadores |
| Partida multiplayer en vivo | Completado | Tablero compartido, timer sincronizado |
| Resultados multiplayer | Completado | Ranking, palabras por jugador |
| Reto Diario (Wordle-style) | Completado | Palabra de 7 letras, 5 intentos, racha |
| Sistema de logros (58 logros) | Completado | 5 categorias, persistencia local |
| Sistema de niveles (15 niveles) | Completado | Basado en puntos de logros |
| Estadisticas locales | Completado | Por modo, tamanyo tablero, racha diaria |
| Perfil de jugador | Completado | Nivel, stats, historial |
| Seleccion de avatar (10 avatares) | Completado | Ficheros .webp |
| Mascota Letri | Completado | Expresiones contextuales |
| Efectos de sonido | Completado | 6 sonidos |
| Feedback haptico | Completado | light/medium/success/error |
| Ajustes (sonido, haptico, notifs) | Completado | Persistido |
| Internacionalizacion (7 idiomas) | Completado | JSON + Flutter gen |
| Tema visual neon (teal/lime/purple) | Completado | Material3 + Google Fonts Poppins |
| Modo Drag y Tap en tablero | Completado | Conmutable en partida |
| Pistas en partida | Completado | DFS sobre tablero actual |
| Compartir resultados | Completado | share_plus |
| Dark mode | En progreso | Opcion en ajustes, tema no aplicado aun |
| Notificaciones push locales | En progreso | Servicio creado, no integrado en flujo |
| Reconexion multiplayer | En progreso | Servicio existe, no completamente probado |
| Definiciones de palabras | Pendiente | Servicio existe, UI no integrada |
| Autenticacion real de usuarios | Pendiente | Se usan IDs anonimos por ahora |
| Sincronizacion perfil a Supabase | Pendiente | Tabla `profiles` existe sin uso |
| Dificultad configurable | Pendiente | Enum GameDifficulty definido, sin usar |
| Ranking/Leaderboard en app | Pendiente | Solo en boogle-web |

---

## Base de Datos y Backend

### Supabase (PostgreSQL en la nube)

**Tablas activas (usadas por la app):**

```sql
game_rooms          -- Salas de juego
  code TEXT PK      -- Codigo de 6 chars (ej: "AB3XYZ")
  host_id TEXT      -- ID del jugador host (timestamp en ms)
  board_size INT    -- 4, 5 o 6
  language TEXT     -- 'es', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT'
                    -- ATENCION: CHECK constraint solo permite 'es','en','fr'
  status TEXT       -- 'waiting' | 'playing' | 'finished'
  created_at, updated_at

room_players        -- Jugadores en sala
  room_code TEXT FK -> game_rooms.code
  player_id TEXT    -- ID anonimo del jugador
  player_name TEXT
  player_avatar TEXT
  is_host BOOL
  joined_at

game_rounds         -- Rondas por sala
  room_code TEXT FK
  round_number INT  -- 1 a 5
  board JSONB       -- [[...], [...]] matriz de letras
  started_at        -- Para sincronizar timer

player_words        -- Palabras encontradas por jugador
  room_code TEXT FK
  round_number INT
  player_id TEXT
  word TEXT
  found_at
  UNIQUE(room_code, round_number, player_id, word)
```

**Tablas existentes pero NO usadas activamente:**
```sql
profiles     -- Para autenticacion futura (auth.users)
game_results -- Resultados finales (no se insertan desde la app actual)
```

### Persistencia Local (SharedPreferences)
- `player_name`, `player_avatar`, `player_language` - identidad
- `user_stats` (JSON) - todas las estadisticas de juego
- `words_history` (JSON array) - historial de palabras encontradas
- `achievements` (JSON map) - estado de cada logro
- `pending_achievements` (JSON array) - logros pendientes de mostrar
- `dictionary_cache_*` + `dictionary_version_*` - cache de diccionarios
- `sound_enabled`, `haptic_enabled`, `notifications_enabled`, `dark_mode`
- `daily_challenge_stats_*` - stats del reto diario por idioma

### Configuracion Backend
- URL y clave Supabase via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
- Sin autenticacion de usuarios: `host_id` y `player_id` son timestamps en ms (`DateTime.now().millisecondsSinceEpoch.toString()`)
- **CRITICO**: ID de jugador se regenera en cada lanzamiento de la app (no persistente)

---

## Convenciones de Codigo

### Nomenclatura
- Clases: `PascalCase` (ej: `GameProvider`, `DailyChallengeScreen`)
- Variables/funciones privadas: `_camelCase` con prefijo guion bajo
- Constantes: `camelCase` en clases estaticas (ej: `AppColors.primary`)
- Archivos: `snake_case.dart`
- Rutas de navegacion: strings con prefijo `/` (ej: `/home`, `/game`, `/create`)

### Servicios
- Todos los servicios son clases con metodos **estaticos** (sin instanciacion)
- No hay inyeccion de dependencias ni DI framework
- Los servicios de estado se pasan via `Provider.of` o `context.read/watch`

### Providers
- Solo 2 providers globales: `AuthProvider` y `GameProvider`
- Se accede con `context.read<T>()` para lectura puntual y `context.watch<T>()` en build

### Localizacion
- Strings de UI: usar `AppLocalizations.of(context).keyName`
- IDs de logros y titulos: claves string que se resuelven en runtime
- Generado automaticamente via `flutter gen-l10n` con `l10n.yaml`

### Navegacion
- Todas las rutas definidas en `main.dart` en `onGenerateRoute`
- Rutas nombradas con `Navigator.pushNamed` / `pushReplacementNamed`
- Argumentos de ruta: `settings.arguments` como `Map<String, dynamic>` o `String`

### Paleta de colores (AppColors en constants.dart)
```dart
primary   = Color(0xFF06B6D4)  // Teal/Cyan neon
secondary = Color(0xFF84CC16)  // Lime green neon
accent    = Color(0xFFA855F7)  // Purple neon
pink      = Color(0xFFEC4899)  // Pink neon
background= Color(0xFF0F172A)  // Dark background
```

### Tablero de juego
- Siempre cuadrado: 4x4, 5x5 o 6x6
- Representado como `List<List<String>>`
- Navegacion en 8 direcciones (incluye diagonales)
- Minimo 3 letras por palabra

---

## Flujos Principales

### 1. Primera instalacion
```
SplashScreen -> LanguageSelectionScreen -> GdprConsentDialog -> WelcomeScreen -> TutorialScreen -> HomeScreen (via /home -> MainScreen)
```

### 2. Regreso a la app
```
SplashScreen -> (GDPR ya aceptado, nombre guardado) -> HomeScreen
```

### 3. Flujo Multiplayer
```
HomeScreen -> MultiplayerMenuScreen -> CreateRoomScreen (host) | JoinRoomScreen (guest)
     -> WaitingRoomScreen (Supabase Realtime: escucha room_players)
     -> GameScreen (Supabase Realtime: escucha game_rounds + room_players)
     -> [5 rondas con descanso entre rondas]
     -> ResultsScreen
     -> HomeScreen
```

### 4. Flujo Practica
```
HomeScreen -> PracticeScreen -> [seleccion modo + tamano tablero] -> Partida local -> PracticeResultsScreen
```

### 5. Flujo Reto Diario
```
MainScreen (tab 4) -> DailyChallengeScreen -> [hasta 5 intentos, tablero fijo] -> Resultado + compartir
```

### 6. Sincronizacion Multiplayer (Supabase Realtime)
- Host crea sala en `game_rooms` + entra en `room_players`
- Guest hace JOIN: inserta en `room_players`
- Ambos se suscriben a `.stream()` de `game_rooms` y `room_players`
- Host inicia juego: inserta en `game_rounds`, cambia status a 'playing'
- Cada jugador carga el tablero desde `game_rounds` y sincroniza su timer
- Palabras encontradas: INSERT en `player_words` + UNIQUE constraint evita duplicados
- Host controla rondas y fin de partida via UPDATE en `game_rooms.status`

---

## Deuda Tecnica y Bugs Conocidos

### CRITICO
1. **BUG DB - language CHECK constraint**: La migracion 004 solo permite `'es','en','fr'` en `game_rooms.language`, pero la app envia `'en_US'`, `'en_GB'`, `'de'`, `'pt_BR'`, `'pt_PT'`. Crear salas en estos idiomas fallara con error Supabase. **Requiere nueva migracion SQL.**

2. ~~**ID de jugador no persistente**~~ — Resuelto. `AuthProvider.loadPlayerInfo` carga `player_id` (UUID de Supabase) o `player_device_id` desde SharedPreferences. Si ninguno existe (primer arranque sin red), genera un UUID v4 local y lo persiste; `verifyOrRecoverPlayer()` lo sustituye por el real cuando el registro completa.

### ALTO
3. ~~**Distribucion de letras siempre en espanol**~~ — Resuelto. `LetterDistribution.getLettersForLanguage(language)` devuelve frecuencias por idioma (es/en/fr/de/pt). Todos los callers de `GameService.generateBoard` y el reto diario ya pasan el idioma. `LetterDistribution.letters` queda sólo como fallback cuando el idioma es null.

4. **SelectionMode duplicado**: El enum `SelectionMode` esta definido identicamente en `game_screen.dart` y `practice_screen.dart`. Deberia estar en `utils/constants.dart` o `models/`.

5. ~~**Strings sin localizar en game_screen.dart**~~ — Resuelto. Todos los mensajes (`exitGame`, `wordAlreadyFound`, `wordInvalid`, `modeTapAutoValidate`, `roundNumber`, etc.) usan `l10n.translate(...)` y existen en los 7 JSON.

6. ~~**namespace vs applicationId inconsistente**~~ — Resuelto. `namespace` y `applicationId` son `com.letrixa.app`. `MainActivity.kt` movida a `kotlin/com/letrixa/app/` con `package com.letrixa.app`.

### MEDIO
7. **Dark mode no implementado**: `SettingsService` guarda la preferencia pero `main.dart` solo tiene un tema claro (Material3). El switch en Settings no tiene efecto visual.

8. **checkConnectivity() siempre retorna true**: `InitializationService.checkConnectivity()` retorna `true` incondicionalmente. La gestion de modo offline no esta implementada.

9. **Calculo de victorias en practica es estimacion**: `StatsService.getTotalGamesWon()` estima victorias en practica como "promedio >= 10 palabras". No hay tracking real de si el jugador "gano" una practica.

10. **GameDifficulty no usado**: El enum `GameDifficulty` y `DifficultyConfig` en `game_mode.dart` no estan conectados a ningun flujo de juego.

11. **_cleanupOldRooms() no awaited**: En `GameProvider.createRoom()` se llama `_cleanupOldRooms()` sin `await`, ejecutandose en background sin manejar errores.

12. **word_definition_service.dart**: Servicio existe pero no hay UI que muestre definiciones de palabras.

### BAJO
13. **print() en game_service.dart**: Uso de `print()` en lugar de `debugPrint()` en `_verifyWordInBoard` y `generateBoardWithBonus`.

14. **Tabla `profiles` y `game_results` en Supabase sin uso**: Existentes en el schema pero la app no lee ni escribe en ellas actualmente.

15. **_playersRefreshTimer de 5 segundos en GameProvider**: Polling adicional cada 5 segundos sobre `room_players` ademas del stream Realtime. Podria eliminarse si el stream es fiable.

---

## Proximos Pasos

### P0 - Bloqueantes
1. **Migrar schema Supabase**: Modificar CHECK en `game_rooms.language` para aceptar los 7 codigos de idioma actuales (`'es','en_US','en_GB','fr','de','pt_BR','pt_PT'`)
2. **Hacer persistente el player ID**: Guardar el ID en SharedPreferences en `AuthProvider` y reutilizarlo entre sesiones

### P1 - Alta prioridad
3. **Distribucion de letras por idioma**: Crear `LetterDistribution` especificas para cada idioma en `constants.dart`
4. **Localizar strings en game_screen.dart**: Mover todos los literales a los archivos JSON de l10n
5. **Implementar dark mode**: Pasar `ThemeMode` dinamico al `MaterialApp` basandose en `SettingsService`

### P2 - Media prioridad
6. **Eliminar SelectionMode duplicado**: Mover enum a `constants.dart` y actualizar imports
7. **Mostrar definiciones de palabras**: Integrar `WordDefinitionService` en la UI post-validacion
8. **Implementar notificaciones**: Conectar `NotificationService` para reto diario
9. **Testing multiplayer**: Probar `ReconnectionService` en escenarios reales
10. **Limpiar GameDifficulty o implementarlo**: Decidir si usar la dificultad o eliminar el enum

### P3 - Baja prioridad
11. **Autenticacion de usuarios**: Implementar login con Supabase Auth para stats persistentes en la nube
12. **Leaderboard en app movil**: Traer el ranking de `boogle-web` a la app
13. **Sincronizar perfil a Supabase**: Usar la tabla `profiles` para stats en la nube
14. **Mejorar checkConnectivity**: Implementar deteccion real de conectividad
15. **Reemplazar print() por debugPrint()**: En `game_service.dart`

---

## Comandos Utiles

### Desarrollo
```bash
# Ejecutar en debug (REQUIERE --dart-define para Supabase)
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...

# O con fichero .env.local (ver run.ps1 en Windows)
./run.ps1

# Regenerar localizaciones (tras modificar archivos JSON en lib/l10n/)
flutter gen-l10n

# Limpiar build
flutter clean && flutter pub get

# Analisis estatico
flutter analyze

# Tests
flutter test
```

### Build Release
```bash
# APK firmado para release
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# App Bundle para Play Store
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...

# O usar build.ps1 en Windows
./build.ps1
```

### Supabase
```bash
# Aplicar migraciones al proyecto Supabase
supabase db push

# Nueva migracion
supabase migration new nombre_migracion
```

### Diagnostico
```bash
# Ver dependencias en uso
flutter pub deps

# Actualizar dependencias
flutter pub upgrade

# Informacion del entorno
flutter doctor -v
```

---

## Notas de Configuracion de Entorno

- Las credenciales Supabase se pasan via `--dart-define` en tiempo de compilacion, NO como variables de entorno en runtime
- El fichero `.env` en la raiz NO se usa directamente (flutter_dotenv esta como dependencia pero la config usa `String.fromEnvironment`)
- El keystore de release esta en `android/upload-keystore.jks` con propiedades en `android/key.properties` (ambos fuera de git)
- Para Android: `minSdk = flutter.minSdkVersion`, `targetSdk = flutter.targetSdkVersion` (delegado a Flutter SDK)
- `isCoreLibraryDesugaringEnabled = true` para soporte Java 8+ en Android API < 26

---

## Release Checklist (Play Store)

### AdMob
- IDs por defecto en `lib/app_config.dart` y `gradle.properties` son los de **TEST** de Google.
- Para release: pasar IDs reales con `--dart-define=ADMOB_BANNER_ID=...`, `--dart-define=ADMOB_INTERSTITIAL_ID=...` y `-PADMOB_APP_ID=ca-app-pub-XXXX~YYYY`.
- `AdService.initialize()` loggea si está en TEST o PROD para verificar.
- `boogle-web/public/app-ads.txt` (no `ads.txt` — Android/iOS usa la spec de IAB para apps móviles) ya tiene el Publisher ID. Tras desplegar la web, comprobar https://letrixa.vercel.app/app-ads.txt y registrar el host como "developer website" en Play Console; AdMob lo rastrea desde ahí.

### Iconos y splash
- Icono fuente: `assets/images/icono_launch.png` (1024x1024).
- Tras tocar `flutter_launcher_icons` o el icono fuente, regenerar:
  ```bash
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
  ```
- Para el listing de Play Store hace falta una versión 512x512 del icono (32-bit PNG). Exportarla manualmente desde el 1024x1024 (no la genera flutter_launcher_icons).
- Feature graphic 1024x500 (PNG/JPG sin transparencia): asset creativo, generarlo a mano con el logo y la mascota Letri.
- Screenshots: al menos 2 en portrait 1080x1920 (16:9) capturadas de la app real.

### Store listing copy
- Textos por idioma listos en `boogle-app/store_listing/{es,en-US,en-GB,fr,de,pt-BR,pt-PT}/`:
  - `title.txt` (≤ 30 chars)
  - `short_description.txt` (≤ 80 chars)
  - `full_description.txt` (≤ 4000 chars)
  - `whats_new.txt` (≤ 500 chars)
- Pegar en Play Console → Crecimiento → Presencia en la tienda → Detalles principales / traducciones.

### Privacy y términos públicos
- Política de privacidad: https://letrixa.vercel.app/privacy
- Términos: https://letrixa.vercel.app/terms
- Pegar la URL de privacy en Play Console → Política → Política de privacidad.

### Auto-cierre de ligas vencidas
- Workflow `.github/workflows/close-expired-custom-leagues.yml` corre todos los días a las 01:15 UTC.
- Llama a `close_expired_custom_leagues()` (definida en migración `016_custom_leagues.sql`).
- Requiere los secrets `SUPABASE_URL` y `SUPABASE_SERVICE_ROLE_KEY` en GitHub.
