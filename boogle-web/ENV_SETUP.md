# Configuración de Variables de Entorno

## Crear archivo .env.local

1. En la carpeta `boogle-web`, crea un archivo llamado `.env.local`

2. Agrega las siguientes variables con tus credenciales de Supabase:

```env
NEXT_PUBLIC_SUPABASE_URL=tu_url_de_supabase_aqui
NEXT_PUBLIC_SUPABASE_ANON_KEY=tu_clave_anonima_aqui
```

## ¿Dónde encontrar las credenciales?

1. Ve a tu proyecto en [Supabase Dashboard](https://app.supabase.com)
2. Ve a **Settings** (Configuración) > **API**
3. Encontrarás:
   - **Project URL**: Esta es tu `NEXT_PUBLIC_SUPABASE_URL`
   - **Project API keys** > **anon public**: Esta es tu `NEXT_PUBLIC_SUPABASE_ANON_KEY`

## Ejemplo

```env
NEXT_PUBLIC_SUPABASE_URL=https://abcdefghijklmnop.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYzODk2NzI5MCwiZXhwIjoxOTU0NTQzMjkwfQ.ejemplo
```

## Importante

- ✅ El archivo `.env.local` ya está en `.gitignore`, así que NO se subirá a Git
- ✅ Las variables deben empezar con `NEXT_PUBLIC_` para que sean accesibles en el cliente
- ✅ No uses espacios alrededor del signo `=`
- ✅ No uses comillas en los valores

## Verificar

Después de crear el archivo, reinicia el servidor de desarrollo:

```bash
npm run dev
```

Si todo está correcto, la aplicación debería conectarse a Supabase sin errores.






