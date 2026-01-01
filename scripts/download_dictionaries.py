#!/usr/bin/env python3
"""
Script para descargar diccionarios de inglés y francés desde GitHub
Basado en los repositorios de wooorm/dictionaries
"""

import json
import requests
import os
from pathlib import Path

# URLs de los diccionarios
DICTIONARIES = {
    'en': {
        'url': 'https://raw.githubusercontent.com/wooorm/dictionaries/main/dictionaries/en-GB/index.dic',
        'output': 'english_words.json'
    },
    'fr': {
        'url': 'https://raw.githubusercontent.com/wooorm/dictionaries/main/dictionaries/fr/index.dic',
        'output': 'french_words.json'
    }
}

def download_dictionary(url):
    """Descarga un diccionario desde una URL"""
    print(f"Descargando desde {url}...")
    try:
        response = requests.get(url, timeout=30)
        response.raise_for_status()
        return response.text
    except Exception as e:
        print(f"Error descargando diccionario: {e}")
        return None

def parse_hunspell_dic(content):
    """Parsea un archivo .dic de Hunspell y extrae las palabras"""
    words = []
    lines = content.strip().split('\n')
    
    # La primera línea suele ser el número de palabras
    # Las siguientes líneas son las palabras (pueden tener flags después de /)
    for line in lines[1:]:  # Saltar la primera línea
        line = line.strip()
        if not line:
            continue
        
        # En formato Hunspell, las palabras pueden tener flags después de /
        # Ejemplo: "word/flag" o solo "word"
        word = line.split('/')[0].strip()
        
        # Filtrar palabras válidas
        if word and len(word) >= 3 and word.isalpha():
            words.append(word.upper())
    
    return words

def filter_words(words, min_length=3, max_length=15):
    """Filtra palabras por longitud y normaliza"""
    filtered = []
    seen = set()
    
    for word in words:
        # Normalizar: quitar acentos y convertir a mayúsculas
        normalized = word.upper()
        
        # Filtrar por longitud
        if min_length <= len(normalized) <= max_length:
            # Evitar duplicados
            if normalized not in seen:
                seen.add(normalized)
                filtered.append(normalized)
    
    return sorted(filtered)

def save_words_to_json(words, output_path):
    """Guarda las palabras en formato JSON"""
    words_list = sorted(list(set(words)))  # Eliminar duplicados y ordenar
    
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(words_list, f, ensure_ascii=False, indent=2)
    
    print(f"Guardadas {len(words_list)} palabras en {output_path}")

def main():
    # Directorio de salida
    output_dir = Path(__file__).parent.parent / 'boogle-app' / 'assets' / 'dictionary'
    output_dir.mkdir(parents=True, exist_ok=True)
    
    print("=" * 60)
    print("Descargador de Diccionarios para LETRIXA")
    print("=" * 60)
    
    for lang_code, config in DICTIONARIES.items():
        print(f"\nProcesando diccionario: {lang_code.upper()}")
        print("-" * 60)
        
        # Descargar diccionario
        content = download_dictionary(config['url'])
        if not content:
            print(f"⚠️  No se pudo descargar el diccionario {lang_code}")
            continue
        
        # Parsear palabras
        print("Parseando palabras...")
        words = parse_hunspell_dic(content)
        print(f"   Palabras encontradas: {len(words)}")
        
        # Filtrar palabras
        print("Filtrando palabras (3-15 letras)...")
        filtered = filter_words(words, min_length=3, max_length=15)
        print(f"   Palabras después del filtro: {len(filtered)}")
        
        # Guardar en JSON
        output_path = output_dir / config['output']
        save_words_to_json(filtered, output_path)
        print(f"[OK] Diccionario {lang_code.upper()} completado")
    
    print("\n" + "=" * 60)
    print("[OK] Proceso completado")
    print("=" * 60)

if __name__ == '__main__':
    main()

