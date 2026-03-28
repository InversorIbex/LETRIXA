#!/usr/bin/env python3
"""
Script para descargar y convertir el diccionario de español de Hunspell
desde el repositorio wooorm/dictionaries.

Uso:
    python scripts/download_hunspell_spanish.py
"""

import json
import re
import urllib.request
from pathlib import Path
import sys
import io

# Configurar encoding UTF-8 para Windows
if sys.platform == 'win32':
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

def download_hunspell_dictionary():
    """
    Descarga el diccionario de español de Hunspell desde wooorm/dictionaries.
    """
    print("📥 Descargando diccionario de español de Hunspell...")
    
    # URL del archivo .dic en el repositorio de wooorm/dictionaries
    dic_url = 'https://raw.githubusercontent.com/wooorm/dictionaries/main/dictionaries/es/index.dic'
    
    words = set()
    
    try:
        print(f"Descargando desde: {dic_url}")
        with urllib.request.urlopen(dic_url) as response:
            data = response.read().decode('utf-8')
            lines = data.split('\n')
            
            # La primera línea suele ser el número de palabras
            # Las siguientes líneas contienen las palabras
            print(f"Procesando {len(lines)} líneas...")
            
            for i, line in enumerate(lines):
                line = line.strip()
                if not line:
                    continue
                
                # Saltar la primera línea si es solo un número
                if i == 0 and line.isdigit():
                    print(f"Total de entradas en diccionario: {line}")
                    continue
                
                # En Hunspell, las palabras pueden tener flags después de /
                # Ejemplo: "palabra/ABC" -> extraer solo "palabra"
                word = line.split('/')[0].strip()
                
                # Normalizar: convertir a mayúsculas y limpiar
                word = word.upper().strip()
                
                # Filtrar palabras válidas:
                # - Mínimo 3 letras
                # - Solo letras (sin números ni caracteres especiales)
                # - Máximo 15 letras (para evitar palabras muy largas)
                if (len(word) >= 3 and 
                    len(word) <= 15 and 
                    word.isalpha() and
                    all(c.isalpha() or c in 'ÑÁÉÍÓÚÜ' for c in word)):
                    words.add(word)
                
                # Mostrar progreso cada 10000 palabras
                if (i + 1) % 10000 == 0:
                    print(f"  Procesadas {i + 1} líneas, {len(words)} palabras únicas...")
        
        print(f"✓ Descargadas y procesadas {len(words)} palabras únicas")
        return words
        
    except urllib.error.HTTPError as e:
        print(f"❌ Error HTTP al descargar: {e}")
        print(f"   Código: {e.code}")
        if e.code == 404:
            print("   El archivo no se encontró. Verifica la URL.")
        return words
    except Exception as e:
        print(f"❌ Error al descargar: {e}")
        return words

def filter_words(words, min_length=3, max_length=15):
    """
    Filtra palabras según criterios adicionales.
    """
    filtered = set()
    for word in words:
        # Asegurar que solo contiene letras válidas en español
        if (min_length <= len(word) <= max_length and 
            word.isalpha() and
            all(c.isalpha() or c in 'ÑÁÉÍÓÚÜ' for c in word)):
            filtered.add(word)
    return filtered

def save_words_to_json(words, output_path):
    """
    Guarda palabras en formato JSON ordenadas alfabéticamente.
    """
    words_list = sorted(list(words))
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(words_list, f, ensure_ascii=False, indent=2)
    print(f"✓ Guardadas {len(words_list)} palabras en {output_path}")

def main():
    print("🚀 Iniciando descarga del diccionario de español de Hunspell...\n")
    
    # Crear directorio de salida
    output_dir = Path('boogle-app/assets/dictionary')
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / 'spanish_words.json'
    
    # Descargar diccionario
    words = download_hunspell_dictionary()
    
    if len(words) < 100:
        print("\n⚠️  No se pudieron descargar suficientes palabras.")
        print("   Verifica tu conexión a internet y la URL del repositorio.")
        return
    
    # Filtrar palabras
    print(f"\n🔍 Filtrando palabras...")
    print(f"   Antes del filtro: {len(words)} palabras")
    words = filter_words(words, min_length=3, max_length=15)
    print(f"   Después del filtro: {len(words)} palabras")
    
    # Guardar en JSON
    print(f"\n💾 Guardando archivo...")
    save_words_to_json(words, output_path)
    
    print(f"\n✅ Proceso completado!")
    print(f"   Archivo guardado en: {output_path}")
    print(f"   Total de palabras: {len(words)}")
    print(f"\n   Nota: El diccionario de Hunspell es más preciso y")
    print(f"   no incluye palabras inventadas como 'RETENE'.")

if __name__ == '__main__':
    main()






