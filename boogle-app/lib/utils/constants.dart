import 'package:flutter/material.dart';
import '../models/game_room.dart';

class AppColors {
  // Colores neon inspirados en el logo LETRIXA (ajustados al estilo del icono)
  static const primary = Color(0xFF06B6D4);      // Teal/Cyan neon
  static const secondary = Color(0xFF84CC16);    // Lime green neon
  static const accent = Color(0xFFA855F7);        // Purple neon
  static const pink = Color(0xFFEC4899);          // Pink neon
  static const background = Color(0xFF0F172A);    // Dark background
  static const surface = Color(0xFF1E293B);
  static const textPrimary = Color(0xFF212121);   // ✅ Negro casi (legible)
  static const textSecondary = Color(0xFF757575); // ✅ Gris medio (legible)
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  
  // Gradientes para efectos visuales
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary, accent],
  );
  
  static const successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, secondary],
  );
  
  // ✅ Sombras para efectos neon - SIN withOpacity (deprecated)
  static List<BoxShadow> get neonShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.5),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];
  
  static List<BoxShadow> get accentShadow => [
    BoxShadow(
      color: accent.withValues(alpha: 0.5),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];
  
  static List<Shadow> get textNeonShadow => [
    Shadow(
      color: primary.withValues(alpha: 0.8),
      blurRadius: 10,
    ),
    Shadow(
      color: accent.withValues(alpha: 0.8),
      blurRadius: 10,
    ),
  ];
}

class GameConfig {
  static const Map<int, int> boardSizes = {
    4: 60,  // 4x4: 1 minuto
    5: 90,  // 5x5: 1.5 minutos
    6: 120, // 6x6: 2 minutos
  };
  
  static const Map<int, int> scoring = {
    3: 1,   // 3 letras: 1 punto
    4: 2,   // 4 letras: 2 puntos
    5: 3,   // 5 letras: 3 puntos
    6: 4,   // 6 letras: 4 puntos
    7: 5,   // 7 letras: 5 puntos
    8: 6,   // 8+ letras: 6+ puntos (progresión lineal: longitud - 2)
  };
  
  static const int maxRounds = 5;
  static const int minWordLength = 3;
  static const int maxPlayers = 8;
}

enum SelectionMode {
  tap,  // Seleccionar letra por letra
  drag, // Arrastrar sobre las letras
}

class LetterDistribution {
  // Distribución española (frecuencia aproximada)
  static const Map<String, int> _es = {
    'A': 12, 'E': 14, 'I': 10, 'O': 9, 'U': 7, 'S': 6, 'N': 5, 'R': 5,
    'L': 4, 'T': 4, 'D': 4, 'C': 4, 'M': 3, 'P': 2, 'B': 2, 'G': 2,
    'F': 2, 'V': 2, 'Y': 1, 'J': 1, 'H': 1, 'Ñ': 1, 'Q': 1, 'X': 1,
    'Z': 1, 'K': 1, 'W': 1,
  };

  // Distribución inglesa (en_US / en_GB)
  static const Map<String, int> _en = {
    'E': 14, 'T': 11, 'A': 10, 'O': 9, 'I': 9, 'N': 8, 'S': 7, 'H': 7,
    'R': 7, 'D': 5, 'L': 5, 'C': 4, 'U': 4, 'M': 3, 'W': 3, 'F': 3,
    'G': 3, 'Y': 3, 'P': 3, 'B': 2, 'V': 2, 'K': 1, 'J': 1, 'X': 1,
    'Q': 1, 'Z': 1,
  };

  // Distribución francesa (sin K, W, Y — poco frecuentes en francés)
  static const Map<String, int> _fr = {
    'E': 17, 'A': 9, 'S': 8, 'I': 8, 'T': 7, 'N': 7, 'R': 7, 'U': 6,
    'L': 6, 'O': 6, 'D': 4, 'C': 4, 'M': 3, 'P': 3, 'V': 2, 'H': 2,
    'F': 2, 'G': 2, 'B': 1, 'J': 1, 'Q': 1, 'X': 1, 'Z': 1,
  };

  // Distribución alemana (con Ü, Ö, Ä)
  static const Map<String, int> _de = {
    'E': 17, 'N': 10, 'S': 8, 'I': 8, 'R': 8, 'A': 7, 'T': 7, 'D': 6,
    'H': 5, 'U': 5, 'L': 5, 'C': 4, 'G': 4, 'M': 4, 'O': 4, 'B': 2,
    'W': 2, 'F': 2, 'K': 2, 'Z': 2, 'V': 1, 'P': 1, 'J': 1, 'Y': 1,
    'Ü': 1, 'Ö': 1, 'Ä': 1,
  };

  // Distribución portuguesa (pt_BR / pt_PT — con Ã, Ç, Õ)
  static const Map<String, int> _pt = {
    'A': 15, 'E': 13, 'O': 11, 'S': 8, 'I': 7, 'R': 7, 'N': 6, 'T': 6,
    'M': 5, 'D': 5, 'U': 5, 'L': 4, 'C': 4, 'P': 3, 'V': 2, 'F': 2,
    'Ã': 2, 'Ç': 1, 'Õ': 1, 'H': 1, 'G': 1, 'B': 1, 'J': 1, 'Z': 1,
    'Q': 1,
  };

  /// Devuelve la distribución de letras correspondiente al idioma del juego.
  static Map<String, int> getLettersForLanguage(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return _es;
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        return _en;
      case GameLanguage.fr:
        return _fr;
      case GameLanguage.de:
        return _de;
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return _pt;
    }
  }

  /// Distribución por defecto (español) — mantiene compatibilidad con Daily Challenge.
  static const Map<String, int> letters = _es;
}