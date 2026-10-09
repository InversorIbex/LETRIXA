import 'package:flutter/material.dart';
import '../models/game_room.dart';

class AppColors {
  // ── Acentos / marca (idénticos en claro y oscuro) ──────────────────────
  // Estos colores se usan para botones, iconos, highlights — son la
  // identidad visual de Letrixa y no cambian entre modos.
  static const primary = Color(0xFF06B6D4);       // Teal/Cyan neon
  static const secondary = Color(0xFF84CC16);     // Lime green neon
  static const accent = Color(0xFFA855F7);        // Purple neon
  static const pink = Color(0xFFEC4899);          // Pink neon
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // ── Backgrounds / surfaces (MODO CLARO – legacy) ───────────────────────
  // background / surface son los originales; siguen referenciados desde
  // varios sitios y se mantienen como compat. Para pantallas nuevas
  // preferir `surfaceFor(context)`.
  static const background = Color(0xFF0F172A);    // Dark background
  static const surface = Color(0xFF1E293B);
  static const textPrimary = Color(0xFF212121);   // Negro casi
  static const textSecondary = Color(0xFF757575); // Gris medio

  // ── Backgrounds / surfaces (MODO OSCURO) ──────────────────────────────
  // Tonos navy/slate desaturados. Pensados para que el texto blanco siga
  // siendo legible y los acentos neón destaquen sin saturar la pantalla.
  static const darkBackground = Color(0xFF0B0F1A); // Navy casi negro
  static const darkSurface = Color(0xFF111827);    // Card / dialog dark
  static const darkSurfaceElevated = Color(0xFF1E293B);
  static const darkTextPrimary = Color(0xFFE5E7EB);
  static const darkTextSecondary = Color(0xFF9CA3AF);

  // ── Gradientes ─────────────────────────────────────────────────────────
  /// Gradiente de marca (modo claro): teal → lime → morado neón.
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary, accent],
  );

  /// Gradiente "noche": navy → slate desaturado. Mantiene la dirección y
  /// sensación del original pero sin saturación, para uso prolongado.
  static const primaryGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B0F1A), // navy profundo
      Color(0xFF111827), // slate-900
      Color(0xFF1F2937), // slate-800
    ],
  );

  static const successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, secondary],
  );

  // ── Helpers context-aware ─────────────────────────────────────────────
  // Resuelven el color/gradiente correcto según Theme.brightness. Las
  // pantallas que quieran soportar modo oscuro deben usar estas APIs en
  // vez de los constantes anteriores.

  /// Gradiente de fondo principal. Neón en claro, navy desaturado en oscuro.
  static LinearGradient primaryGradientFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? primaryGradientDark
        : primaryGradient;
  }

  /// Color de fondo plano (sin gradiente).
  static Color backgroundFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBackground
        : Colors.white;
  }

  /// Color para cards/diálogos/contenedores que antes eran blancos.
  static Color surfaceFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSurface
        : Colors.white;
  }

  /// Variante elevada de surface (para nested cards).
  static Color surfaceElevatedFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSurfaceElevated
        : const Color(0xFFF3F4F6);
  }

  /// Texto principal sobre fondo blanco/oscuro.
  static Color textPrimaryFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextPrimary
        : textPrimary;
  }

  /// Texto secundario.
  static Color textSecondaryFor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextSecondary
        : textSecondary;
  }

  // ── Sombras neon ──────────────────────────────────────────────────────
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

/// URLs públicas de LETRIXA. Fuente única para los textos de compartir.
class AppUrls {
  /// Web oficial (el apex responde 308 → www, válido para texto compartido;
  /// para App Links usar siempre www.letrixa.app).
  static const String web = 'https://letrixa.app';

  /// Ficha de la app en Google Play.
  static const String playStore =
      'https://play.google.com/store/apps/details?id=com.letrixa.app';
}

/// Rutas de los assets de la app. Fuente única para evitar duplicar listas.
class AppAssets {
  /// Avatares disponibles para el jugador (Avatar_1..Avatar_25).
  ///
  /// Los ficheros se empaquetan por carpeta (`assets/images/avatars/` en
  /// pubspec), así que añadir uno nuevo NO basta: hay que listarlo aquí, que es
  /// de donde tiran el onboarding y la pantalla de cambio de avatar.
  static const List<String> avatars = [
    'assets/images/avatars/Avatar_1.webp',
    'assets/images/avatars/Avatar_2.webp',
    'assets/images/avatars/Avatar_3.webp',
    'assets/images/avatars/Avatar_4.webp',
    'assets/images/avatars/Avatar_5.webp',
    'assets/images/avatars/Avatar_6.webp',
    'assets/images/avatars/Avatar_7.webp',
    'assets/images/avatars/Avatar_8.webp',
    'assets/images/avatars/Avatar_9.webp',
    'assets/images/avatars/Avatar_10.webp',
    'assets/images/avatars/Avatar_11.webp',
    'assets/images/avatars/Avatar_12.webp',
    'assets/images/avatars/Avatar_13.webp',
    'assets/images/avatars/Avatar_14.webp',
    'assets/images/avatars/Avatar_15.webp',
    'assets/images/avatars/Avatar_16.webp',
    'assets/images/avatars/Avatar_17.webp',
    'assets/images/avatars/Avatar_18.webp',
    'assets/images/avatars/Avatar_19.webp',
    'assets/images/avatars/Avatar_20.webp',
    'assets/images/avatars/Avatar_21.webp',
    'assets/images/avatars/Avatar_22.webp',
    'assets/images/avatars/Avatar_23.webp',
    'assets/images/avatars/Avatar_24.webp',
    'assets/images/avatars/Avatar_25.webp',
  ];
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
    'F': 2, 'G': 2, 'B': 1, 'J': 1, 'Q': 1, 'X': 1, 'Z': 1, 'Y': 1,
  };

  // Sin Ä Ö Ü: el diccionario alemán las escribe como A O U (SCHÖN → SCHON),
  // así que esas fichas nunca formaban palabra. Su peso pasa a A, O y U.
  static const Map<String, int> _de = {
    'E': 17, 'N': 10, 'S': 8, 'I': 8, 'R': 8, 'A': 8, 'T': 7, 'D': 6,
    'H': 5, 'U': 6, 'L': 5, 'C': 4, 'G': 4, 'M': 4, 'O': 5, 'B': 2,
    'W': 2, 'F': 2, 'K': 2, 'Z': 2, 'V': 1, 'P': 1, 'J': 1, 'Y': 1,
  };

  // Distribución italiana (sin J, K, W, X, Y — ausentes en italiano nativo)
  static const Map<String, int> _it = {
    'A': 12, 'E': 12, 'I': 11, 'O': 10, 'N': 7, 'R': 7, 'T': 6, 'L': 6,
    'S': 5, 'C': 5, 'D': 4, 'U': 4, 'M': 4, 'P': 3, 'V': 3, 'G': 2,
    'B': 2, 'F': 2, 'Z': 2, 'H': 1, 'Q': 1,
  };

  // Sin Ã Ç Õ: el diccionario portugués va sin diacríticos (MÃE → MAE), así
  // que esas fichas nunca formaban palabra. Su peso pasa a A, C y O.
  static const Map<String, int> _pt = {
    'A': 17, 'E': 13, 'O': 12, 'S': 8, 'I': 7, 'R': 7, 'N': 6, 'T': 6,
    'M': 5, 'D': 5, 'U': 5, 'L': 4, 'C': 5, 'P': 3, 'V': 2, 'F': 2,
    'H': 1, 'G': 1, 'B': 1, 'J': 1, 'Z': 1, 'Q': 1,
  };

  // Distribución neerlandesa (A–Z; sin acentos en juego)
  static const Map<String, int> _nl = {
    'E': 18, 'N': 10, 'A': 7, 'T': 7, 'I': 6, 'R': 6, 'O': 6, 'D': 6,
    'S': 4, 'L': 4, 'G': 3, 'V': 3, 'H': 2, 'K': 2, 'M': 2, 'U': 2,
    'B': 2, 'P': 2, 'W': 2, 'J': 1, 'Z': 1, 'C': 1, 'F': 1, 'Q': 1,
    'X': 1, 'Y': 1,
  };

  // Distribución indonesia (A–Z puro)
  static const Map<String, int> _id = {
    'A': 19, 'N': 9, 'E': 8, 'I': 7, 'T': 5, 'R': 5, 'K': 5, 'S': 4,
    'M': 4, 'U': 4, 'G': 4, 'D': 4, 'P': 3, 'L': 3, 'B': 3, 'H': 3,
    'O': 3, 'Y': 1, 'J': 1, 'C': 1, 'W': 1, 'F': 1, 'V': 1, 'Z': 1,
  };

  // Distribución turca (29 letras; I sin punto e İ con punto son distintas; sin Q W X)
  static const Map<String, int> _tr = {
    'A': 12, 'E': 9, 'İ': 9, 'N': 7, 'R': 7, 'L': 6, 'I': 5, 'K': 5,
    'D': 5, 'M': 4, 'Y': 3, 'U': 3, 'T': 3, 'S': 3, 'B': 3, 'O': 3,
    'Ü': 2, 'Ş': 2, 'Z': 2, 'G': 1, 'Ç': 1, 'H': 1, 'Ğ': 1, 'V': 1,
    'C': 1, 'Ö': 1, 'P': 1, 'F': 1, 'J': 1,
  };

  // Distribución polaca (+Ą Ć Ę Ł Ń Ó Ś Ź Ż; sin Q V X)
  static const Map<String, int> _pl = {
    'A': 9, 'I': 8, 'O': 8, 'E': 8, 'Z': 6, 'N': 6, 'R': 5, 'W': 5,
    'S': 4, 'T': 4, 'C': 4, 'Y': 4, 'K': 4, 'D': 3, 'P': 3, 'M': 3,
    'U': 3, 'J': 2, 'L': 2, 'Ł': 2, 'B': 2, 'G': 1, 'H': 1, 'F': 1,
    'Ą': 1, 'Ę': 1, 'Ó': 1, 'Ś': 1, 'Ć': 1, 'Ń': 1, 'Ż': 1, 'Ź': 1,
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
      case GameLanguage.it:
        return _it;
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return _pt;
      case GameLanguage.nl:
        return _nl;
      case GameLanguage.id:
        return _id;
      case GameLanguage.tr:
        return _tr;
      case GameLanguage.pl:
        return _pl;
    }
  }

  /// Distribución por defecto (español) — mantiene compatibilidad con Daily Challenge.
  static const Map<String, int> letters = _es;
}