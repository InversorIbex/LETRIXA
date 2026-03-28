@echo off
echo 🔍 Descargando palabras en español para LETRIXA...
echo.

REM Crear directorio si no existe
if not exist "boogle-app\assets\dictionary" mkdir "boogle-app\assets\dictionary"

REM Intentar ejecutar el script Python
python scripts\download_words.py

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ⚠️ Error ejecutando el script Python
    echo.
    echo Alternativa: Descarga manualmente palabras en español y guárdalas como:
    echo boogle-app\assets\dictionary\spanish_words.json
    echo.
    echo Formato requerido: ["PALABRA1", "PALABRA2", ...]
    echo Todas en MAYÚSCULAS, mínimo 3 letras
    echo.
    pause
) else (
    echo.
    echo ✅ Proceso completado!
    echo.
    pause
)






