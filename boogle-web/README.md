# LETRIXA - Web Next.js

Sitio web oficial de LETRIXA con landing page y rankings.

## Características

- 🏠 Landing page atractiva
- 📊 Rankings globales y semanales
- 📱 Enlaces de descarga de la app
- 📖 Sección "Cómo Jugar"
- ⚡ SSR con Next.js 14

## Configuración

1. Instala las dependencias:
```bash
npm install
```

2. Configura las variables de entorno:
```bash
cp .env.example .env.local
```

3. Edita `.env.local` con tus credenciales de Supabase

4. Ejecuta el servidor de desarrollo:
```bash
npm run dev
```

## Estructura

```
app/
├── layout.tsx          # Layout principal
├── page.tsx            # Landing page
├── rankings/
│   └── page.tsx        # Página de rankings
└── globals.css         # Estilos globales
```

## Tecnologías

- Next.js 14 (App Router)
- TypeScript
- Tailwind CSS
- Supabase Client

## Despliegue

Puedes desplegar en Vercel, Netlify o cualquier plataforma que soporte Next.js.

```bash
npm run build
npm start
```

