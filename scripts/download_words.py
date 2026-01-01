#!/usr/bin/env python3
"""
Script para descargar y convertir palabras en español del repositorio tube42/wordlists
o de otras fuentes disponibles.

Uso:
    python scripts/download_words.py
"""

import json
import re
import urllib.request
from pathlib import Path

def download_spanish_words_from_github():
    """
    Intenta descargar palabras en español desde diferentes fuentes.
    """
    print("Buscando fuentes de palabras en español...")
    
    # Opción 1: Repositorio alternativo con palabras en JSON
    # Si el repositorio tube42 no tiene formato JSON, usamos otras fuentes
    
    sources = [
        {
            'name': 'Lista de palabras comunes en español',
            'url': 'https://raw.githubusercontent.com/Lingwars/todosloscorpus/main/data/es.json',
            'format': 'json'
        },
        # Puedes agregar más fuentes aquí
    ]
    
    words = set()
    
    for source in sources:
        try:
            print(f"Descargando desde: {source['name']}")
            with urllib.request.urlopen(source['url']) as response:
                data = response.read().decode('utf-8')
                
                if source['format'] == 'json':
                    words_data = json.loads(data)
                    # Adaptar según la estructura del JSON
                    if isinstance(words_data, list):
                        words.update(w.upper() for w in words_data if isinstance(w, str))
                    elif isinstance(words_data, dict):
                        # Si es un diccionario, extraer las claves o valores
                        words.update(k.upper() for k in words_data.keys() if isinstance(k, str))
                        words.update(v.upper() for v in words_data.values() if isinstance(v, str))
            
            print(f"✓ Descargadas {len(words)} palabras unicas")
        except Exception as e:
            print(f"Error descargando desde {source['name']}: {e}")
            continue
    
    return words

def load_words_from_text_file(file_path):
    """
    Carga palabras desde un archivo de texto (una por línea).
    """
    words = set()
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            for line in f:
                word = line.strip().upper()
                # Filtrar palabras válidas (solo letras, mínimo 3 caracteres)
                if word and len(word) >= 3 and word.isalpha():
                    words.add(word)
    except FileNotFoundError:
        print(f"Archivo no encontrado: {file_path}")
    return words

def normalize_spanish_word(word):
    """
    Normaliza palabras en español:
    - Convierte a mayúsculas
    - Opcionalmente remueve acentos (para compatibilidad)
    """
    word = word.upper().strip()
    # Remover acentos opcional (descomentar si es necesario)
    # word = word.replace('Á', 'A').replace('É', 'E').replace('Í', 'I')
    # word = word.replace('Ó', 'O').replace('Ú', 'U').replace('Ñ', 'N')
    return word

def filter_words(words, min_length=3, max_length=15):
    """
    Filtra palabras según criterios:
    - Longitud mínima y máxima
    - Solo letras (sin números ni caracteres especiales)
    """
    filtered = set()
    for word in words:
        word = normalize_spanish_word(word)
        if (min_length <= len(word) <= max_length and 
            word.isalpha() and 
            len(word) >= 3):
            filtered.add(word)
    return filtered

def save_words_to_json(words, output_path):
    """
    Guarda palabras en formato JSON.
    """
    words_list = sorted(list(words))
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(words_list, f, ensure_ascii=False, indent=2)
    print(f"Guardadas {len(words_list)} palabras en {output_path}")

def main():
    import sys
    import io
    # Configurar encoding UTF-8 para Windows
    if sys.platform == 'win32':
        sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
    
    print("🚀 Iniciando descarga y procesamiento de palabras en español...\n")
    
    # Crear directorio de salida
    output_dir = Path('boogle-app/assets/dictionary')
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / 'spanish_words.json'
    
    # Intentar descargar desde GitHub
    words = download_spanish_words_from_github()
    
    # Si no se descargaron palabras, usar diccionario básico extendido
    if len(words) < 100:
        print("No se pudieron descargar suficientes palabras.")
        print("Usando diccionario basico extendido...")
        words = get_extended_basic_dictionary()
    
    # Filtrar palabras
    print(f"\nFiltrando palabras...")
    print(f"   Antes del filtro: {len(words)} palabras")
    words = filter_words(words, min_length=3, max_length=15)
    print(f"   Despues del filtro: {len(words)} palabras")
    
    # Guardar en JSON
    save_words_to_json(words, output_path)
    
    print(f"\n✓ Proceso completado!")
    print(f"   Archivo guardado en: {output_path}")
    print(f"   Total de palabras: {len(words)}")

def get_extended_basic_dictionary():
    """
    Diccionario básico extendido con más palabras comunes en español.
    """
    # Lista extendida de palabras comunes
    basic_words = """
    casa mesa silla perro gato agua fuego tierra aire sol luna estrella
    árbol flor hoja raíz palabra letra texto libro papel lápiz bolígrafo
    coche auto carretera calle ciudad país mundo amor vida tiempo hora día
    noche mañana tarde comida pan leche huevo carne pescado fruta manzana
    naranja plátano uva fresa cereza familia padre madre hermano hermana
    hijo hija amigo amiga persona gente hombre mujer niño escuela clase
    profesor alumno estudiar aprender trabajo oficina empleo dinero comprar
    vender música canción bailar cantar tocar instrumento deporte fútbol
    baloncesto tenis natación correr color rojo azul verde amarillo negro
    blanco número uno dos tres cuatro cinco seis siete ocho nueve diez
    cien mil millón caballo vaca oveja cerdo gallina pájaro pez mar río
    lago montaña valle bosque campo jardín habitación cocina baño sala
    comedor ventana puerta techo suelo pared sofá cama armario espejo
    lámpara televisión ordenador teléfono móvil internet correo mensaje
    foto video película serie programa noticia periódico revista radio
    sonido voz canto baile teatro cine concierto fiesta celebración
    cumpleaños boda navidad año mes semana minuto segundo lunes martes
    miércoles jueves viernes sábado domingo enero febrero marzo abril
    mayo junio julio agosto septiembre octubre noviembre diciembre
    primavera verano otoño invierno calor frío lluvia nieve viento nube
    cielo océano isla continente pueblo barrio avenida plaza parque
    edificio apartamento tienda restaurante hotel hospital universidad
    biblioteca museo estadio gimnasio piscina playa granja huerto tronco
    rama fruto semilla hierba pasto musgo liquen hongo setas verdura
    hortaliza tomate lechuga zanahoria cebolla ajo pimiento pepino
    calabacín berenjena patata batata maíz trigo arroz avena cebada
    centeno girasol olivo naranjo limonero manzano peral cerezo
    melocotonero almendro nogal castaño roble pino abeto cedro eucalipto
    bambú palmera coco piña mango aguacate papaya guayaba maracuyá
    frambuesa arándano mora grosella kiwi pasa higo dátil albaricoque
    ciruela melocotón nectarina sandía melón calabaza zapallo chayote
    jícama rábano remolacha apio espárrago alcachofa col coliflor brócoli
    repollo colinabo nabo rutabaga acelga espinaca endivia rúcula
    canónigos berro perifollo eneldo hierbabuena menta albahaca orégano
    tomillo romero salvia laurel perejil cilantro cebollino ajete
    pimienta cayena paprika cúrcuma jengibre canela nuez moscada clavo
    anís comino coriandro hinojo estragón mejorana alcaravea sésamo
    linaza chía quinoa amaranto mijo teff espelta kamut farro
    fideos espaguetis macarrones tallarines canelones lasaña raviolis
    gnocchi risotto paella gazpacho salmorejo ajoblanco vichyssoise
    crema sopa caldo consomé puré guiso estofado cocido potaje aliño
    aderezo vinagreta mayonesa mostaza ketchup chimichurri pesto
    boloñesa carbonara puttanesca arrabiata napolitana bechamel velouté
    española holandesa bearnesa choron mousseline aurora suprema alemana
    portuguesa veneciana genovesa piemontesa romana milanesa normanda
    bretona provenzal borgoñona perigordina gascona languedociana
    alsaciana lorenesa champagne cognac armagnac madeira oporto jerez
    """
    
    words = set()
    for word in basic_words.split():
        word = word.strip().upper()
        if word and len(word) >= 3:
            words.add(word)
    
    return words

if __name__ == '__main__':
    main()

