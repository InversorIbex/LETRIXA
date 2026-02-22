# LETRIXA

Juego de palabras en Flutter con modos de práctica, desafío diario y multijugador en tiempo real sobre Supabase.

## Características principales

- Modo individual con 3 variantes: `classic`, `infinite`, `explorer`.
- Modo multijugador por salas (`create/join`) con sincronización en tiempo real.
- Desafío diario por idioma con palabra objetivo de 7 letras y sharing de resultado.
- Sistema de logros y niveles de jugador.
- Estadísticas locales avanzadas y gráficos de progreso.
- Soporte multilenguaje: `es`, `en_US`, `en_GB`, `fr`, `de`, `pt_BR`, `pt_PT`.

## Stack técnico

- Flutter + Dart
- Provider (`AuthProvider`, `GameProvider`)
- Supabase (`supabase_flutter`) para backend multijugador y realtime
- SharedPreferences para persistencia local
- `audioplayers`, `flutter_local_notifications`, `share_plus`, `fl_chart`

## Estructura del proyecto

```text
lib/
  main.dart
  models/
  providers/
  screens/
  services/
  utils/
  widgets/
  mixins/
assets/
  dictionary/
  images/
  sounds/
```

Documentación adicional:

- `AUDIT_REPORT.md`
- `ARCHITECTURE.md`
- `CODING_GUIDELINES.md`
- `GAME_DESIGN.md`
- `API_REFERENCE.md`
- `DEPLOYMENT_CHECKLIST.md`

## Requisitos

- Flutter SDK `>=3.0.0 <4.0.0`
- Android SDK (actualmente sólo existe carpeta `android/` en el repo)
- Variables de entorno en `.env`:
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY`

## Ejecutar en local

1. Instalar dependencias:

```bash
flutter pub get
```

2. Verificar entorno:

```bash
flutter doctor
```

3. Ejecutar la app:

```bash
flutter run
```

## Build de producción

Android APK:

```bash
flutter build apk --release
```

Android App Bundle (Play Store):

```bash
flutter build appbundle --release
```

## Estado actual importante

- Existe auditoría completa en `AUDIT_REPORT.md` con hallazgos críticos y acciones.
- Hay incoherencias detectadas antes de release (rutas, i18n, assets de audio, secrets expuestos).
- Revisar `DEPLOYMENT_CHECKLIST.md` antes de publicar.
