# ARCHITECTURE

## Diagrama de arquitectura

```mermaid
flowchart TD
  UI[Flutter UI\nScreens + Widgets] --> P[Provider Layer\nAuthProvider + GameProvider]
  UI --> S[Static Services]
  P --> S
  S --> SP[SharedPreferences\nconfig, stats, achievements, cache]
  S --> SB[Supabase\nrooms, players, rounds, words]
  S --> AS[Assets\ndictionary, sounds, images, l10n]
```

## Flujo de navegación principal

```mermaid
flowchart TD
  Splash[/ /] --> Lang[/language-selection/]
  Splash --> GDPR[/gdpr/]
  Splash --> Welcome[/welcome/]
  Splash --> Tutorial[/tutorial/]
  Splash --> Home[/home -> MainScreen/]

  Home --> Practice[/practice/]
  Home --> Daily[/daily-challenge/]
  Home --> MultiMenu[/multiplayer-menu/]

  MultiMenu --> Create[/create/]
  MultiMenu --> Join[/join/]
  Create --> Waiting[/waiting_room/]
  Join --> Waiting
  Waiting --> Game[/game/]
  Game --> Results[/results/]
```

## Gestión de estado y datos

### Análisis

- Se usa `Provider` con dos fuentes globales:
  - `AuthProvider`: identidad local (id, nombre, avatar, idioma).
  - `GameProvider`: estado multijugador de sala/ronda/tablero/timer.
- El resto del estado se gestiona con `setState` por pantalla.
- Persistencia local en `SharedPreferences` para:
  - estadísticas (`StatsService`), logros (`AchievementService`), daily challenge, idioma y ajustes.
- Sincronización remota en Supabase para multijugador:
  - `game_rooms`, `room_players`, `game_rounds`, `player_words`.

### Estado Actual

✅ Separación mínima clara entre estado de sesión (`AuthProvider`) y juego multijugador (`GameProvider`)

⚠️ Mezcla extensa de `Provider` + `setState` con lógica de negocio en pantallas grandes

⚠️ Servicios estáticos sin inyección de dependencias (dificulta testeo)

### Recomendaciones

1. Extraer view-models por pantalla compleja (`Practice`, `DailyChallenge`, `Profile`).
2. Migrar servicios críticos a contratos inyectables.
3. Unificar estrategia de estado (Provider + controllers o Riverpod/Bloc, pero no híbrido no controlado).

## Estructura de carpetas

### Análisis

- `lib/screens/`: 24 pantallas (muy concentradas en archivos grandes).
- `lib/services/`: 17 servicios estáticos.
- `lib/widgets/`: 8 widgets reutilizables.
- `lib/models/`: 6 modelos de dominio.
- `lib/providers/`: 2 providers globales.
- `lib/utils/`: constantes, i18n custom y utilidades.
- `lib/l10n/`: JSON de traducciones + archivo generado.

### Estado Actual

✅ Estructura por capas y nombres `snake_case.dart` consistente

⚠️ Pantallas y servicios con alto tamaño/carga de responsabilidades

❌ i18n duplicado en dos sistemas (`lib/utils/app_localizations.dart` y `lib/l10n/app_localizations.dart`)

### Recomendaciones

1. Dividir pantallas >500 líneas en sub-widgets y controllers.
2. Mover reglas de negocio de `screens/` a `services/` o `domain/`.
3. Mantener un único sistema de localización.

## Pantallas y dependencias (resumen)

| Screen | Providers | Services principales |
|---|---|---|
| `splash_screen.dart` | `AuthProvider` | `InitializationService`, `TutorialService`, `GdprService` |
| `home_screen.dart` | `AuthProvider` | `TutorialService` |
| `practice_screen.dart` | `AuthProvider` | `GameService`, `DictionaryService`, `StatsService`, `AudioService`, `HapticService`, `AchievementService`, `MascotService` |
| `daily_challenge_screen.dart` | `AuthProvider` | `DailyChallengeService`, `AudioService`, `HapticService`, `AchievementService`, `MascotService` |
| `create_room_screen.dart` | `GameProvider`, `AuthProvider` | `RoomCleanupService` |
| `join_room_screen.dart` | `GameProvider`, `AuthProvider` | `RoomCleanupService` |
| `waiting_room_screen.dart` | `GameProvider`, `AuthProvider` | `ReconnectionService`, `RoomCleanupService` |
| `game_screen.dart` | `GameProvider`, `AuthProvider` | `DictionaryService`, `AudioService`, `HapticService` |
| `results_screen.dart` | `GameProvider`, `AuthProvider` | `StatsService`, `AchievementService`, `AudioService`, `HapticService` |
| `profile_screen.dart` | `AuthProvider` | `StatsService`, `DailyChallengeService` |
| `achievements_screen.dart` | `AuthProvider` | `AchievementService`, `StatsService`, `DailyChallengeService` |
| `settings_screen.dart` | - | `AudioService`, `NotificationService` |

## Hallazgos críticos de arquitectura

- Ruta inconsistente: `join_room_screen.dart` usa `'/waiting-room'` pero `main.dart` define `'/waiting_room'`.
- `game_screen.dart` vuelve a ejecutar `joinRoom` en `initState` aunque el join ya suele ocurrir en pantalla previa.
- `info_screen.dart` importa `lib/l10n/app_localizations.dart` (generado con `supportedLocales` vacío) en lugar del sistema activo de `lib/utils/app_localizations.dart`.

