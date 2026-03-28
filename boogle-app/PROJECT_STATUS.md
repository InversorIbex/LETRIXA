# PROJECT_STATUS.md — Estado del Proyecto LETRIXA

> Generado: 2026-03-06
> Rama activa: `fix/security-critical`
> Version: 1.0.0+1

---

## Tabla de Features

| Feature | Estado | Archivos Clave | Notas |
|---|---|---|---|
| Splash Screen | Completado | `screens/splash_screen.dart` | Animacion fade+scale, logica de navegacion inicial |
| Seleccion de idioma | Completado | `screens/language_selection_screen.dart`, `models/game_room.dart` (GameLanguage) | Primera instalacion. 7 idiomas. |
| Consentimiento GDPR | Completado | `screens/gdpr_consent_screen.dart`, `services/gdpr_service.dart`, `widgets/gdpr_consent_dialog.dart` | Bloqueo si rechaza |
| Onboarding (nombre+avatar) | Completado | `screens/welcome_screen.dart`, `providers/auth_provider.dart` | Persiste en SharedPreferences |
| Tutorial interactivo | Completado | `screens/tutorial_screen.dart`, `services/tutorial_service.dart`, `models/tutorial_step.dart` | Solo se muestra una vez |
| Navegacion principal (5 tabs) | Completado | `screens/main_screen.dart`, `widgets/app_bottom_bar.dart` | PageView, tabs: Home/Logros/Perfil/Ajustes/Reto Diario |
| Home Screen | Completado | `screens/home_screen.dart` | Accesos directos a modos de juego, frases motivacionales |
| Modo Practica - Classic | Completado | `screens/practice_screen.dart` | Timer configurable, tablero aleatorio |
| Modo Practica - Infinite | Completado | `screens/practice_screen.dart` | Sin limite de tiempo, tableros continuos |
| Modo Practica - Explorer | Completado | `screens/practice_screen.dart`, `services/game_service.dart` | Palabras bonus pre-colocadas (5+6 letras), pistas |
| Resultados de practica | Completado | `screens/practice_results_screen.dart` | Stats de la sesion |
| Modo Multiplayer completo | Completado | `screens/game_screen.dart`, `providers/game_provider.dart`, `services/game_service.dart` | Supabase Realtime, 5 rondas, hasta 8 jugadores |
| Crear sala | Completado | `screens/create_room_screen.dart` | Codigo 6 chars, QR code, seleccion tamano+idioma |
| Unirse a sala | Completado | `screens/join_room_screen.dart` | Codigo manual o escaner QR |
| Sala de espera | Completado | `screens/waiting_room_screen.dart` | Realtime players list, solo host puede iniciar |
| Resultados multiplayer | Completado | `screens/results_screen.dart` | Ranking, palabras de cada jugador |
| Reto Diario | Completado | `screens/daily_challenge_screen.dart`, `services/daily_challenge_service.dart` | Wordle 7 letras, 5 intentos, racha diaria, compartir |
| Sistema de logros (58) | Completado | `services/achievement_service.dart`, `models/achievement.dart`, `screens/achievements_screen.dart` | 5 categorias, pendientes entre sesiones |
| Dialog logro desbloqueado | Completado | `widgets/achievement_unlock_dialog.dart`, `mixins/achievement_checker_mixin.dart` | Animacion al desbloquear |
| Sistema de niveles (15) | Completado | `models/player_level.dart`, `services/achievement_service.dart` | Basado en puntos de logros + logros requeridos |
| Estadisticas locales | Completado | `services/stats_service.dart` | Por modo (practica/multi/diario), por tamano tablero |
| Perfil + nivel del jugador | Completado | `screens/profile_screen.dart` | Stats, nivel, progreso |
| Graficas de estadisticas | Completado | `widgets/stats_charts.dart` | fl_chart, distribucion por longitud de palabra |
| Seleccion de avatar | Completado | `screens/avatar_selection_screen.dart`, `widgets/avatar_widget.dart` | 10 avatares .webp |
| Mascota Letri | Completado | `services/mascot_service.dart`, `widgets/mascot_widget.dart` | Multiples expresiones contextuales |
| Sistema de sonido | Completado | `services/audio_service.dart` | tap, success, error, celebration, game_over, victory |
| Feedback haptico | Completado | `services/haptic_service.dart` | light/medium/success/error |
| Diccionarios (5 idiomas) | Completado | `services/dictionary_service.dart`, `assets/dictionary/` | Cache en SharedPreferences, version hash |
| Generacion de tablero | Completado | `services/game_service.dart` | Random + DFS para Explorer mode |
| Validacion de palabras (DFS) | Completado | `services/game_service.dart` | DFS 8 direcciones, sin reutilizar celdas |
| Modo drag + tap en tablero | Completado | `screens/game_screen.dart`, `screens/practice_screen.dart` | Conmutable en partida |
| Sistema de puntuacion | Completado | `services/game_service.dart` | length - 2 puntos (3L=1pt, 4L=2pt...) |
| Pistas en partida | Completado | `screens/game_screen.dart`, `screens/practice_screen.dart` | DFS sobre tablero, muestra palabra sin contar para stats |
| Localizacion i18n (7 idiomas) | Completado | `lib/l10n/*.json`, `utils/app_localizations.dart` | Generado con flutter gen-l10n |
| Ajustes de la app | Completado | `screens/settings_screen.dart`, `services/settings_service.dart` | Sonido, haptico, notificaciones |
| Compartir resultados | Completado | `screens/daily_challenge_screen.dart` | share_plus |
| GDPR - Politica de privacidad | Completado | `screens/privacy_policy_screen.dart` | |
| GDPR - Terminos y condiciones | Completado | `screens/terms_conditions_screen.dart` | |
| Pantalla Acerca de | Completado | `screens/about_screen.dart` | |
| Transiciones de navegacion | Completado | `main.dart` | fade/scale/rightToLeft/bottomToTop segun ruta |
| Dark mode | En progreso | `services/settings_service.dart`, `screens/settings_screen.dart` | Opcion guardada pero tema claro hardcodeado en MaterialApp |
| Notificaciones locales | En progreso | `services/notification_service.dart` | Servicio implementado, no integrado en flujo de app |
| Reconexion multiplayer | En progreso | `services/reconnection_service.dart` | Implementado, necesita pruebas en dispositivos reales |
| Limpieza de salas (background) | En progreso | `services/room_cleanup_service.dart`, `providers/game_provider.dart` | Logica duplicada en dos lugares |
| Definicion de palabras | Pendiente | `services/word_definition_service.dart` | Servicio existe, ninguna pantalla lo consume |
| Autenticacion de usuarios | Pendiente | `providers/auth_provider.dart` | IDs anonimos por sesion; tabla `profiles` en Supabase sin usar |
| Leaderboard en app movil | Pendiente | - | Existe en boogle-web, no portado a la app |
| Dificultad configurable | Pendiente | `models/game_mode.dart` | Enum GameDifficulty definido, nunca instanciado |
| Stats en la nube | Pendiente | - | Actualmente todo local; tabla `game_results` sin usar |

---

## TODOs Encontrados en el Codigo

> Nota: No hay comentarios `// TODO` explicitamente, pero si hay implementaciones incompletas detectadas:

| Archivo | Linea | Problema | Severidad |
|---|---|---|---|
| `services/initialization_service.dart` | 41 | `checkConnectivity()` siempre retorna `true`. Comentario: "Por ahora siempre true, se puede mejorar" | Media |
| `services/game_service.dart` | 152, 178 | Uso de `print()` en lugar de `debugPrint()` en metodos de produccion | Baja |
| `providers/game_provider.dart` | 96 | `_cleanupOldRooms()` llamado sin `await` en `createRoom()` — fire-and-forget sin manejo de error | Media |
| `providers/game_provider.dart` | 530 | `Future.delayed(Duration(hours:1))` para cleanup — no se cancela si el provider se destruye antes | Media |
| `screens/game_screen.dart` | 103-111 | Strings de modo tap/drag hardcodeados en espanol: `'Modo: Toca letra por letra (auto-valida)'`, `'Modo: Arrastra sobre las letras'` | Media |
| `screens/game_screen.dart` | 333-338 | Mensajes de error hardcodeados: `'Palabra ya encontrada'`, `'Palabra no valida'`, `'Palabra muy corta'` | Media |
| `screens/game_screen.dart` | 737-747 | Texto `'DESCANSO'` y `'Siguiente ronda en unos segundos...'` hardcodeados en espanol | Media |
| `screens/game_screen.dart` | 526-541 | Dialog de salida con `'?Salir de la partida?'` y `'Si sales ahora...'` hardcodeados | Media |
| `screens/game_screen.dart` | 56-61 | `joinRoom()` llamado en `initState` via `addPostFrameCallback` — si GameScreen se reconstruye, puede unirse doble | Alta |
| `providers/auth_provider.dart` | 21 | `_playerId` generado como timestamp en cada instanciacion — NO persiste entre sesiones | Alta |
| `utils/constants.dart` | 80-87 | `LetterDistribution.letters` usa distribucion espanola para TODOS los idiomas | Alta |
| `supabase/migrations/004_add_language_to_game_rooms.sql` | - | CHECK constraint solo acepta `'es','en','fr'` pero la app envia `'en_US','en_GB','de','pt_BR','pt_PT'` | Critica |
| `screens/game_screen.dart` + `screens/practice_screen.dart` | 14-17 | Enum `SelectionMode` definido identicamente en ambos archivos | Baja |
| `models/game_mode.dart` | 9-38 | `GameDifficulty` y `DifficultyConfig` definidos pero nunca usados en ningun flujo | Baja |
| `services/word_definition_service.dart` | - | Servicio implementado pero ninguna pantalla lo usa | Baja |
| `services/reconnection_service.dart` | - | Servicio implementado pero no integrado en el flujo de reconexion de GameScreen | Media |
| `services/room_cleanup_service.dart` | - | Logica de limpieza duplicada con `_cleanupOldRooms()` en GameProvider | Baja |

---

## Inconsistencias Detectadas

| Tipo | Descripcion | Impacto |
|---|---|---|
| Schema DB vs App | Migration 004 restringe idioma a 3 valores, app maneja 7 | CRITICO: falla al crear sala en aleman/portugues |
| Android IDs | `namespace = com.letrixa.boogle_app` vs `applicationId = com.letrixa.app` | Cosmético pero puede confundir en Play Store |
| Distribucion letras | Siempre espanol aunque el juego sea en ingles/aleman/frances | Afecta gameplay calidad |
| ID de jugador | Regenerado en cada sesion; stats multiplayer no rastreables por jugador | Funcional pero impide analytics reales |
| Tabla profiles | Existe en Supabase con foreign key a `auth.users` pero app no usa auth | Deuda arquitectural |
| Tabla game_results | Existe en schema pero app no inserta en ella post-partida | Datos perdidos |
| Stats wins practice | Calculadas como estimacion (10 palabras = ganaste) en lugar de dato real | Metricas inexactas |
| flutter_dotenv | Importado como dependencia pero la config usa `String.fromEnvironment`, no dotenv | Dependencia innecesaria |

---

## Dependencias que Podrian Necesitar Actualizacion

| Paquete | Version Actual | Razon de Revision |
|---|---|---|
| `supabase_flutter` | ^2.5.0 | Supabase v3 en desarrollo, revisar changelog |
| `audioplayers` | 6.1.0 (pinado) | Version pinada explicitamente, no usa `^`. Revisar si hay fix de bugs criticos |
| `audioplayers_android` | 5.0.0 (pinado) | Idem anterior |
| `mobile_scanner` | ^5.2.3 | Cambia APIs frecuentemente, verificar compatibilidad |
| `flutter_local_notifications` | ^17.2.3 | API ha tenido cambios mayores entre versiones |
| `intl` | ^0.20.0 | Vinculado a flutter_localizations, actualizar con cuidado |
| `fl_chart` | ^0.69.0 | API estable pero revisar si hay breaking changes |
| `page_transition` | ^2.1.0 | Package pequeno, verificar mantenimiento activo |

---

## Estado del Build Android

| Aspecto | Estado | Detalle |
|---|---|---|
| Compilacion debug | Funciona | Build cache presente en `/build` |
| Firma release | Configurado | `key.properties` + `upload-keystore.jks` presentes |
| Minificacion | Habilitado | `isMinifyEnabled = true`, `isShrinkResources = true` en release |
| Desugaring | Habilitado | `coreLibraryDesugaring` para Java 8+ en API < 26 |
| MultidEx | Habilitado | `multiDexEnabled = true` |
| Target SDK | Delegado a Flutter | `flutter.targetSdkVersion` |
| Google Services | No presente | No hay `google-services.json` → Firebase NO configurado |

---

## Arquitectura del Proyecto Web Relacionado

El repositorio contiene tambien `boogle-web/` (Next.js) con:
- Rankings globales
- Pagina publica
- Usa el mismo Supabase

Y `supabase/` con las migraciones SQL compartidas.
