#!/usr/bin/env python3
"""
Script para descargar palabras en español desde el paquete npm 'an-array-of-spanish-words'
Tiene ~636,000 palabras en español.

Uso:
    python scripts/download_spanish_words_npm.py
"""

import json
import subprocess
import sys
import os
from pathlib import Path

def install_npm_package():
    """
    Instala el paquete npm an-array-of-spanish-words
    """
    print("Instalando paquete npm: an-array-of-spanish-words...")
    try:
        # Crear directorio temporal para npm
        temp_dir = Path('temp_npm_download')
        temp_dir.mkdir(exist_ok=True)
        
        # Cambiar al directorio temporal
        os.chdir(temp_dir)
        
        # Inicializar npm si no existe package.json
        if not Path('package.json').exists():
            subprocess.run(['npm', 'init', '-y'], check=True, capture_output=True)
        
        # Instalar el paquete
        result = subprocess.run(
            ['npm', 'install', 'an-array-of-spanish-words'],
            capture_output=True,
            text=True
        )
        
        if result.returncode != 0:
            print(f"Error instalando npm: {result.stderr}")
            return None
        
        print("✓ Paquete instalado correctamente")
        
        # Volver al directorio original
        os.chdir('..')
        
        return temp_dir / 'node_modules' / 'an-array-of-spanish-words'
        
    except FileNotFoundError:
        print("Error: npm no encontrado. Asegurate de tener Node.js instalado.")
        return None
    except Exception as e:
        print(f"Error: {e}")
        os.chdir('..')
        return None

def load_words_from_npm_package(package_path):
    """
    Carga las palabras desde el paquete npm instalado.
    """
    print("Cargando palabras desde el paquete npm...")
    
    # El paquete tiene un archivo index.js que exporta el array
    # O podemos buscar archivos JSON/datos directamente
    possible_paths = [
        package_path / 'index.js',
        package_path / 'words.json',
        package_path / 'spanish-words.json',
        package_path / 'data.json',
    ]
    
    words = set()
    
    # Intentar leer desde index.js (común en paquetes npm)
    index_file = package_path / 'index.js'
    if index_file.exists():
        try:
            # Leer el archivo y extraer el array
            with open(index_file, 'r', encoding='utf-8') as f:
                content = f.read()
                # Buscar el array en el código
                # Formato típico: module.exports = ['palabra1', 'palabra2', ...]
                import re
                # Buscar arrays entre corchetes
                matches = re.findall(r'\[(.*?)\]', content, re.DOTALL)
                if matches:
                    # Intentar parsear como JSON
                    for match in matches:
                        try:
                            # Limpiar y formatear
                            words_str = '[' + match + ']'
                            words_list = json.loads(words_str)
                            if isinstance(words_list, list):
                                words.update(w.upper() for w in words_list if isinstance(w, str))
                        except:
                            pass
        except Exception as e:
            print(f"Error leyendo index.js: {e}")
    
    # Si no encontramos palabras, intentar método alternativo
    if len(words) < 100:
        print("Intentando método alternativo...")
        # Usar Node.js para extraer las palabras
        try:
            extract_script = package_path.parent.parent / 'extract_words.js'
            with open(extract_script, 'w', encoding='utf-8') as f:
                f.write("""
const words = require('an-array-of-spanish-words');
const fs = require('fs');
fs.writeFileSync('words.json', JSON.stringify(words, null, 2));
""")
            
            # Ejecutar el script
            os.chdir(package_path.parent.parent)
            subprocess.run(['node', 'extract_words.js'], check=True)
            
            # Leer el JSON generado
            words_file = package_path.parent.parent / 'words.json'
            if words_file.exists():
                with open(words_file, 'r', encoding='utf-8') as f:
                    words_list = json.load(f)
                    words = set(w.upper() for w in words_list if isinstance(w, str))
                words_file.unlink()  # Eliminar archivo temporal
            extract_script.unlink()  # Eliminar script temporal
            
        except Exception as e:
            print(f"Error con método alternativo: {e}")
    
    return words

def download_via_npm_direct():
    """
    Método directo: usar npm para obtener el paquete y extraer las palabras.
    """
    print("Descargando palabras usando npm directamente...")
    
    try:
        # Crear script temporal de Node.js
        extract_script = Path('temp_extract_words.js')
        with open(extract_script, 'w', encoding='utf-8') as f:
            f.write("""
const words = require('an-array-of-spanish-words');
const fs = require('fs');
const path = require('path');

// Convertir a mayúsculas y filtrar
const filteredWords = words
    .filter(w => typeof w === 'string' && w.length >= 3 && w.length <= 15)
    .map(w => w.toUpperCase())
    .filter(w => /^[A-ZÑ]+$/.test(w)); // Solo letras y Ñ

// Guardar en JSON
const outputPath = path.join(__dirname, 'boogle-app', 'assets', 'dictionary', 'spanish_words.json');
fs.mkdirSync(path.dirname(outputPath), { recursive: true });
fs.writeFileSync(outputPath, JSON.stringify(filteredWords, null, 2), 'utf-8');

console.log(`Guardadas ${filteredWords.length} palabras en ${outputPath}`);
""")
        
        # Instalar el paquete globalmente o localmente
        print("Instalando paquete npm...")
        result = subprocess.run(
            ['npm', 'install', 'an-array-of-spanish-words'],
            capture_output=True,
            text=True
        )
        
        if result.returncode != 0:
            print("Error instalando paquete. Intentando método alternativo...")
            return False
        
        # Ejecutar el script de extracción
        print("Extrayendo palabras...")
        result = subprocess.run(
            ['node', 'temp_extract_words.js'],
            capture_output=True,
            text=True
        )
        
        # Limpiar
        extract_script.unlink(missing_ok=True)
        
        if result.returncode == 0:
            print(result.stdout)
            return True
        else:
            print(f"Error: {result.stderr}")
            return False
            
    except FileNotFoundError:
        print("Error: Node.js no encontrado. Necesitas tener Node.js instalado.")
        return False
    except Exception as e:
        print(f"Error: {e}")
        return False

def main():
    import io
    # Configurar encoding UTF-8 para Windows
    if sys.platform == 'win32':
        sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
    
    print("=" * 60)
    print("Descargador de palabras en español")
    print("Fuente: npm package 'an-array-of-spanish-words' (~636,000 palabras)")
    print("=" * 60)
    print()
    
    # Intentar método directo con Node.js
    success = download_via_npm_direct()
    
    if not success:
        print("\nIntentando método alternativo...")
        # Método alternativo: descargar manualmente
        print("\nSi el método automático falla, puedes:")
        print("1. Instalar manualmente: npm install an-array-of-spanish-words")
        print("2. Ejecutar este script Node.js:")
        print("""
const words = require('an-array-of-spanish-words');
const fs = require('fs');
const filtered = words
    .filter(w => w.length >= 3 && w.length <= 15)
    .map(w => w.toUpperCase())
    .filter(w => /^[A-ZÑ]+$/.test(w));
fs.writeFileSync('boogle-app/assets/dictionary/spanish_words.json', 
    JSON.stringify(filtered, null, 2), 'utf-8');
console.log(`Guardadas ${filtered.length} palabras`);
""")
    
    print("\n" + "=" * 60)
    print("Proceso completado!")
    print("=" * 60)

if __name__ == '__main__':
    main()






