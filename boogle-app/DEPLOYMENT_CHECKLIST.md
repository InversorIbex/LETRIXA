# DEPLOYMENT_CHECKLIST

## Requisitos técnicos

### Análisis

- Proyecto Flutter con módulo `android/` presente.
- No existe carpeta `ios/` en el repositorio actual.
- Usa Supabase y `.env` para configuración runtime.

### Estado Actual

✅ Android listo para build

⚠️ iOS no está preparado (falta módulo iOS)

❌ `.env` está incluido en `flutter/assets`, riesgo de exponer secretos

### Recomendaciones

1. Ejecutar `flutter create . --platforms=ios` si se publicará en App Store.
2. Quitar `.env` de assets de `pubspec.yaml`.
3. Mover configuración sensible a `--dart-define` o secure delivery en CI.

## Play Store checklist

- `flutter pub get`
- `flutter analyze` sin errores bloqueantes
- `flutter test` en verde
- `flutter build appbundle --release`
- Configurar `applicationId` final en `android/app/build.gradle.kts`
- Configurar firma release (`keystore`, `key.properties`, `signingConfigs`)
- Verificar permisos Android reales usados (notificaciones, red, etc.)
- Revisar `AndroidManifest.xml` (exported, intent filters, queries)
- Subir AAB al Play Console (Internal testing primero)
- Completar ficha de tienda: título, descripción corta/larga, categoría, contacto
- Subir assets de listing:
  - icono 512x512
  - feature graphic 1024x500
  - screenshots por dispositivo
- Completar Data Safety (qué datos se recopilan/comparten)
- Política de privacidad pública accesible desde la app y Play Console
- Revisión de contenido (target audience, ads, UGC si aplica)

## Apple App Store checklist

- Crear módulo iOS si no existe
- Configurar Team/Bundle Identifier en Xcode
- Configurar signing (Certificates, Profiles)
- Ajustar `Info.plist` (permisos, localizaciones, metadatos)
- `flutter build ios --release` (o archive desde Xcode)
- Subir build con Xcode Organizer o Transporter
- App Store Connect:
  - App Information
  - Pricing and Availability
  - Privacy Nutrition Labels
  - App Privacy Policy URL
  - Capturas por tamaño requerido
- Revisar cumplimiento de políticas (tracking, privacidad, contenido)

## Testing requerido antes de release

- Smoke test de navegación completa
- Flujo de onboarding: splash -> idioma -> GDPR -> welcome -> tutorial/home
- Modo práctica: 3 modos + timer + score + logros
- Multijugador: crear sala, unir, iniciar partida, finalizar, resultados
- Daily challenge: ganar, perder, rejugar mismo día, compartir
- Ajustes: audio/notificaciones
- i18n: revisar 7 idiomas sin keys crudas en UI
- Offline/online transitions en multijugador

## Política de privacidad y términos

- Publicar URL final de privacidad y términos (pantallas ya existen)
- Confirmar correspondencia entre texto legal y comportamiento real
- Describir explícitamente:
  - datos almacenados localmente
  - datos enviados a Supabase
  - notificaciones
  - sharing social

## Bloqueadores actuales detectados por auditoría

- Ruta rota: `'/waiting-room'` vs `'/waiting_room'`.
- Claves/secretos expuestos (`lib/config.dart` + `.env` en assets).
- i18n inconsistente (`utils/app_localizations.dart` vs `l10n/app_localizations.dart`).
- Assets de audio faltantes (`victory`, `game_over`).
- Test base roto (`test/widget_test.dart` referencia `MyApp` inexistente).
- Diccionario alemán mal referenciado (`deutsch_words.json` inexistente).
