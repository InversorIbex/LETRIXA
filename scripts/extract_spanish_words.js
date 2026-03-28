/**
 * Script Node.js para extraer palabras del paquete npm 'an-array-of-spanish-words'
 * y guardarlas en el formato JSON requerido por la app Flutter.
 * 
 * Uso:
 *   1. npm install an-array-of-spanish-words
 *   2. node scripts/extract_spanish_words.js
 */

const words = require('an-array-of-spanish-words');
const fs = require('fs');
const path = require('path');

console.log('📥 Cargando palabras del paquete npm...');
console.log(`   Total de palabras en el paquete: ${words.length}`);

// Filtrar y normalizar palabras
console.log('\n🔍 Filtrando palabras...');
const filteredWords = words
    .filter(w => {
        // Solo strings
        if (typeof w !== 'string') return false;
        // Longitud entre 3 y 15 caracteres (óptimo para el juego)
        if (w.length < 3 || w.length > 15) return false;
        // Solo letras (incluyendo Ñ y acentos)
        if (!/^[A-Za-zÁÉÍÓÚÑáéíóúñ]+$/.test(w)) return false;
        return true;
    })
    .map(w => {
        // Convertir a mayúsculas
        // Normalizar acentos (opcional - descomentar si quieres sin acentos)
        return w.toUpperCase()
            // .normalize('NFD').replace(/[\u0300-\u036f]/g, '') // Remover acentos
            .trim();
    })
    .filter(w => w.length >= 3) // Verificar nuevamente después de normalizar
    .filter((w, index, self) => self.indexOf(w) === index); // Eliminar duplicados

console.log(`   Después del filtro: ${filteredWords.length} palabras únicas`);

// Crear directorio si no existe
const outputPath = path.join(__dirname, '..', 'boogle-app', 'assets', 'dictionary', 'spanish_words.json');
const outputDir = path.dirname(outputPath);
if (!fs.existsSync(outputDir)) {
    fs.mkdirSync(outputDir, { recursive: true });
}

// Ordenar alfabéticamente
filteredWords.sort();

// Guardar en JSON
fs.writeFileSync(outputPath, JSON.stringify(filteredWords, null, 2), 'utf-8');

console.log(`\n✅ Guardadas ${filteredWords.length} palabras en:`);
console.log(`   ${outputPath}`);
console.log(`\n📊 Estadísticas:`);
console.log(`   - Palabras de 3 letras: ${filteredWords.filter(w => w.length === 3).length}`);
console.log(`   - Palabras de 4 letras: ${filteredWords.filter(w => w.length === 4).length}`);
console.log(`   - Palabras de 5 letras: ${filteredWords.filter(w => w.length === 5).length}`);
console.log(`   - Palabras de 6+ letras: ${filteredWords.filter(w => w.length >= 6).length}`);






