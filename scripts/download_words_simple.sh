#!/bin/bash
# Script simple para descargar palabras en español

echo "🔍 Descargando palabras en español..."

# Crear directorio si no existe
mkdir -p boogle-app/assets/dictionary

# Intentar descargar desde diferentes fuentes
echo "📥 Intentando descargar desde repositorios públicos..."

# Opción 1: Repositorio Lingwars (si está disponible)
curl -s "https://raw.githubusercontent.com/Lingwars/todosloscorpus/main/data/es.json" -o /tmp/spanish_words.json 2>/dev/null

if [ -f /tmp/spanish_words.json ]; then
    echo "✅ Archivo descargado"
    # Convertir a formato simple si es necesario
    python3 -c "
import json
import sys
try:
    with open('/tmp/spanish_words.json', 'r', encoding='utf-8') as f:
        data = json.load(f)
    words = []
    if isinstance(data, list):
        words = [w.upper() for w in data if isinstance(w, str) and len(w) >= 3]
    elif isinstance(data, dict):
        words = [k.upper() for k in data.keys() if isinstance(k, str) and len(k) >= 3]
    words = sorted(list(set(words)))
    with open('boogle-app/assets/dictionary/spanish_words.json', 'w', encoding='utf-8') as f:
        json.dump(words, f, ensure_ascii=False, indent=2)
    print(f'✅ Convertidas {len(words)} palabras')
except Exception as e:
    print(f'⚠️ Error: {e}')
    sys.exit(1)
"
else
    echo "⚠️ No se pudo descargar. Usando diccionario básico extendido..."
    # El script Python tiene un diccionario básico de respaldo
    python3 scripts/download_words.py
fi

echo "✅ Proceso completado"






