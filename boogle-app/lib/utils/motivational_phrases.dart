// utils/motivational_phrases.dart
import 'dart:math';

class MotivationalPhrases {
  // 🎉 FRASES MOTIVADORAS PARA ACIERTOS/ÉXITOS
  static final List<String> successPhrases = [
    // Entusiasmo y celebración
    '¡Increíble! ¡Eres un genio de las palabras! 🎉',
    '¡Fantástico! ¡Sigue así campeón! 🏆',
    '¡Brutal! ¡Estás en racha! 🔥',
    '¡Espectacular! ¡Nadie te para! ⚡',
    '¡Magistral! ¡Qué nivel tienes! 🌟',
    '¡Impresionante! ¡Eres imparable! 💪',
    '¡Genial! ¡Vas como un cohete! 🚀',
    '¡Excelente! ¡Sigue brillando! ✨',
    '¡Perfecto! ¡Eres una máquina! 🎯',
    '¡Wow! ¡Qué talento! 🌈',
    
    // Admiración y reconocimiento
    '¡Eres un crack! ¡Qué bien lo haces! 🎪',
    '¡Bravo! ¡Digno de un maestro! 📚',
    '¡Sobresaliente! ¡Qué precisión! 🎨',
    '¡Magnífico! ¡Pura habilidad! 💎',
    '¡Tremendo! ¡Qué dominio! 👑',
    '¡Asombroso! ¡Eres todo un pro! 🎮',
    '¡Brillante! ¡Pura inteligencia! 🧠',
    '¡Formidable! ¡Sigues superándote! 📈',
    '¡Sensacional! ¡Qué nivel! 🏅',
    '¡Extraordinario! ¡Sigue así! 🌠',
    
    // Ánimo y motivación
    '¡Así se hace! ¡Un paso más hacia la gloria! 🎖️',
    '¡Sigue adelante! ¡Lo estás petando! 💥',
    '¡No pares! ¡Estás imparable! 🦸',
    '¡Continúa! ¡Vas por el buen camino! 🛤️',
    '¡Adelante! ¡Cada vez mejor! 📊',
    '¡Vas bien! ¡Sigue escalando! 🧗',
    '¡Así! ¡Eres una leyenda! 🏰',
    '¡Dale! ¡Estás que lo bordas! 🎭',
    '¡Vamos! ¡A por más victorias! 🏁',
    '¡Ánimo! ¡Ya eres un experto! 🎓',
    
    // Diversión y humor
    '¡BOOM! ¡Eso es una palabra de oro! 💰',
    '¡CRACK! ¡Las letras te obedecen! 🔮',
    '¡ZAS! ¡Otra más a la saca! 🎒',
    '¡TOMA! ¡Qué golazo de palabra! ⚽',
    '¡BINGO! ¡Eres el rey del tablero! 👑',
    '¡POW! ¡Menuda jugada! 🎲',
    '¡WOW! ¡Eso merece una medalla! 🥇',
    '¡YEAH! ¡Estás on fire! 🔥',
    '¡BOOM SHAKALAKA! ¡Imparable! 🏀',
    '¡GOLAZO! ¡Pura magia! ✨',
    
    // Superación personal
    '¡Cada día mejor! ¡Sigue creciendo! 🌱',
    '¡Tu esfuerzo da frutos! ¡Enhorabuena! 🍎',
    '¡Lo lograste! ¡Eres capaz de todo! 🌟',
    '¡Qué evolución! ¡Admirable! 🦋',
    '¡Superándote día a día! ¡Bien hecho! 📅',
    '¡Tu dedicación se nota! ¡Orgullo! 💪',
    '¡Vas mejorando! ¡Sigue entrenando! 🏋️',
    '¡Qué progreso! ¡Impresionante! 📈',
    '¡Cada logro cuenta! ¡Felicidades! 🎊',
    '¡Estás aprendiendo genial! ¡Sigue! 📖',
  ];

  // 😢 FRASES MOTIVADORAS PARA FALLOS (pero siempre positivas)
  static final List<String> failurePhrases = [
    // Ánimo y apoyo
    '¡Tranquilo! ¡Los grandes también fallan! 💪',
    '¡No pasa nada! ¡Sigue intentándolo! 🌟',
    '¡Ánimo! ¡La próxima será mejor! 🌈',
    '¡Venga! ¡Tú puedes con esto! 💙',
    '¡Dale! ¡Estás cerca del éxito! 🎯',
    '¡Vamos! ¡No te rindas! 🦁',
    '¡Arriba ese ánimo! ¡Tú vales mucho! ⭐',
    '¡Sigue! ¡Los errores enseñan! 📚',
    '¡Adelante! ¡Cada intento suma! ➕',
    '¡Respira! ¡La próxima es tuya! 🌬️',
    
    // Aprendizaje y mejora
    '¡De los errores se aprende! ¡Sigue! 🧠',
    '¡Cada fallo te hace más fuerte! 💪',
    '¡Aprendiste algo nuevo! ¡Genial! 📖',
    '¡Esto es solo práctica! ¡Mejoras! 🎯',
    '¡No hay error, hay experiencia! 🌱',
    '¡Equivocarse es humano! ¡Levántate! 🦸',
    '¡Cada intento te acerca al éxito! 🚀',
    '¡Los campeones también fallan! 🏆',
    '¡Prueba otra estrategia! ¡Confía! 🔄',
    '¡Está bien fallar! ¡Sigue aprendiendo! 📚',
    
    // Positividad y persistencia
    '¡La próxima vez lo clavas! ¡Confiamos! 🎪',
    '¡Casi! ¡Estás muy cerca! 🎯',
    '¡Uy! ¡Pero qué cerca estabas! 😅',
    '¡No importa! ¡Sigue jugando! 🎮',
    '¡Piensa diferente! ¡Tú puedes! 💭',
    '¡Respira hondo! ¡A por la siguiente! 🌬️',
    '¡Tienes potencial! ¡No pares! 🌟',
    '¡Sigue intentando! ¡Lo conseguirás! 🔥',
    '¡Tómate un respiro! ¡Vuelve con fuerza! ☕',
    '¡No te agobies! ¡Relájate y disfruta! 🧘',
    
    // Humor y empatía
    '¡Ups! ¡Las letras se rebelaron! 😂',
    '¡Auch! ¡Esa palabra era difícil! 😅',
    '¡Eh! ¡Hasta yo me equivoco! 🤖',
    '¡Oops! ¡Nadie es perfecto! 😊',
    '¡Vaya! ¡Esa era complicada! 🤔',
    '¡Jolín! ¡Pero estuviste cerca! 😬',
    '¡Argh! ¡Las palabras son traicioneras! 🏴‍☠️',
    '¡Ay! ¡El diccionario es cruel! 📕',
    '¡Uff! ¡Esa no la sabía ni yo! 🤷',
    '¡Caramba! ¡Vaya palabra difícil! 😵',
    
    // Resiliencia
    '¡Levántate! ¡Los grandes siguen! 🥊',
    '¡Sacúdete el polvo! ¡Vamos! 🧹',
    '¡Persistir es de valientes! ¡Tú vales! 🛡️',
    '¡Caer está bien! ¡Levantarse, mejor! 🌅',
    '¡Sigue luchando! ¡Eres un guerrero! ⚔️',
    '¡No te rindas! ¡El éxito viene! 🏅',
    '¡Vuelta a empezar! ¡Con más fuerza! 🔁',
    '¡Respira! ¡Reorganiza! ¡Ataca! 🎯',
    '¡Esto es solo un bache! ¡Sigue! 🛣️',
    '¡Tu momento llegará! ¡Ten fe! 🙏',
  ];

  /// Obtener una frase aleatoria de éxito
  static String getSuccessPhrase() {
    final random = Random();
    return successPhrases[random.nextInt(successPhrases.length)];
  }

  /// Obtener una frase aleatoria de fallo
  static String getFailurePhrase() {
    final random = Random();
    return failurePhrases[random.nextInt(failurePhrases.length)];
  }

  /// Obtener una frase según el resultado
  static String getPhrase(bool isSuccess) {
    return isSuccess ? getSuccessPhrase() : getFailurePhrase();
  }

  /// Obtener una frase según puntuación (para modo práctica)
  static String getPhraseByScore(int score, int maxScore) {
    final percentage = (score / maxScore * 100).toInt();
    
    if (percentage >= 80) {
      return getSuccessPhrase(); // Excelente
    } else if (percentage >= 50) {
      // Bien, pero puede mejorar
      final random = Random();
      return random.nextBool() ? getSuccessPhrase() : failurePhrases[random.nextInt(10)];
    } else {
      return getFailurePhrase(); // Necesita mejorar
    }
  }

  /// Obtener una frase según cantidad de palabras encontradas
  static String getPhraseByWords(int wordsFound) {
    if (wordsFound >= 15) {
      return getSuccessPhrase(); // Excelente
    } else if (wordsFound >= 10) {
      return getSuccessPhrase(); // Bien
    } else if (wordsFound >= 5) {
      // Regular
      final random = Random();
      return random.nextBool() ? getSuccessPhrase() : getFailurePhrase();
    } else {
      return getFailurePhrase(); // Necesita mejorar
    }
  }
}