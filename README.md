# LETRIXA 🎲


22/02/2026 - CONTINUAR EN  PROBLEMAS P1 (2 horas) *****

Aplicación multijugador de palabras en español con diseño moderno y neon.

## Estructura del Proyecto

```
LETRIXA/
├── boogle-app/          # App Flutter (Android/iOS)
├── boogle-web/          # Web Next.js (Landing + Rankings)
└── supabase/            # Configuración y esquema de Supabase
```

## Características

- 🎮 Partidas multijugador en tiempo real (hasta 8 jugadores)
- 📱 App móvil nativa (Flutter)
- 🌐 Web oficial con rankings globales
- 🏆 Sistema de rankings mundial y semanal
- 📊 Tableros de 4x4, 5x5 y 6x6
- ✅ Validación de palabras con diccionario RAE

## Tecnologías

- **App**: Flutter 3.x
- **Web**: Next.js 14 (App Router)
- **Backend**: Supabase (PostgreSQL + Realtime)
- **Autenticación**: Supabase Auth (opcional)

## Instalación

### App Flutter
```bash
cd boogle-app
flutter pub get
flutter run
```

### Web Next.js
```bash
cd boogle-web
npm install
npm run dev
```

### Supabase
1. Crear proyecto en [Supabase](https://supabase.com)
2. Ejecutar migraciones desde `supabase/migrations/`
3. Configurar variables de entorno

## Licencia

MIT

