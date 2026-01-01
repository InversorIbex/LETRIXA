# LETRIXA - App Flutter

Aplicación móvil multijugador para jugar LETRIXA.

## Características

- 🎮 Partidas multijugador en tiempo real
- 📱 Interfaz intuitiva y colorida
- 🔍 Escaneo de códigos QR para unirse a partidas
- ✅ Validación de palabras con diccionario español
- 🏆 Sistema de puntuación por longitud de palabra
- 👤 Perfiles de jugador con avatares

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada
├── config.dart              # Configuración de Supabase
├── models/                  # Modelos de datos
│   ├── game_room.dart
│   └── player.dart
├── providers/               # State management
│   ├── auth_provider.dart
│   └── game_provider.dart
├── screens/                 # Pantallas de la app
│   ├── home_screen.dart
│   ├── create_room_screen.dart
│   ├── join_room_screen.dart
│   ├── game_screen.dart
│   └── results_screen.dart
├── services/                # Servicios
│   ├── dictionary_service.dart
│   └── game_service.dart
└── utils/                   # Utilidades
    └── constants.dart
```

## Configuración

1. Configura tus credenciales de Supabase en `lib/config.dart`
2. Ejecuta `flutter pub get`
3. Ejecuta `flutter run`

## Dependencias Principales

- `supabase_flutter`: Backend y tiempo real
- `qr_code_scanner`: Escaneo de códigos QR
- `qr_flutter`: Generación de códigos QR
- `provider`: Gestión de estado
- `google_fonts`: Tipografías

## Notas

- El diccionario se carga desde `assets/dictionary/spanish_words.json`
- Los jugadores no registrados pueden jugar partidas privadas
- El registro es opcional para participar en rankings

