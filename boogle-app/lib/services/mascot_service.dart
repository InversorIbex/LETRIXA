// services/mascot_service.dart - VERSIÓN CON SELECCIÓN DINÁMICA
import 'package:flutter/material.dart';
import 'dart:math';
import '../widgets/mascot_widget.dart';
import '../utils/app_localizations.dart';
import '../models/game_room.dart';

class MascotService {
  /// Obtener mascota y frase para Desafío Diario
  static MascotData getDailyChallengeData({
    required BuildContext context,
    required bool isSuccess,
    required int attempts,
    GameLanguage? language,
  }) {
    final l10n = AppLocalizations.of(context);
    
    if (isSuccess) {
      if (attempts == 1) {
        // Primera jugada perfecta - LETRI especial
        return MascotData(
          mood: _getSpecialSuccessMood(language),
          phrase: l10n.translate('motivationSuccess31'), // BOOM! Primera y única!
        );
      } else {
        // Frase aleatoria de éxito con LETRI dinámico
        return MascotData(
          mood: _getRandomSuccessMood(language),
          phrase: _getRandomSuccessPhrase(l10n),
        );
      }
    } else {
      // Fallo después de 5 intentos
      return MascotData(
        mood: MascotMood.sad,
        phrase: _getRandomFailurePhrase(l10n),
      );
    }
  }

  /// Obtener mascota y frase para Modo Práctica
  static MascotData getPracticeData({
    required BuildContext context,
    required int wordsFound,
    required int totalScore,
    required int boardSize,
    GameLanguage? language,
  }) {
    final l10n = AppLocalizations.of(context);
    
    if (wordsFound >= 25) {
      // Rendimiento ÉPICO - LETRIs súper especiales
      return MascotData(
        mood: _getEpicMood(),
        phrase: l10n.translate('motivationSuccess39'), // BOOM SHAKALAKA!
      );
    } else if (wordsFound >= 20) {
      // Rendimiento excepcional - LETRIs de celebración
      return MascotData(
        mood: _getCelebrationMood(),
        phrase: _getRandomSuccessPhrase(l10n),
      );
    } else if (wordsFound >= 15) {
      // Excelente - LETRI feliz con variación
      return MascotData(
        mood: _getRandomSuccessMood(language),
        phrase: _getRandomSuccessPhrase(l10n),
      );
    } else if (wordsFound >= 10) {
      // Bien - LETRI positivo
      return MascotData(
        mood: _getGoodMood(),
        phrase: _getRandomSuccessPhrase(l10n),
      );
    } else if (wordsFound >= 5) {
      // Regular - LETRI neutral
      return MascotData(
        mood: MascotMood.thinking,
        phrase: l10n.translate('motivationSuccess24'), // ¡Continúa! ¡Vas por buen camino!
      );
    } else {
      // Necesita mejorar - LETRI motivador
      return MascotData(
        mood: MascotMood.confused,
        phrase: _getRandomFailurePhrase(l10n),
      );
    }
  }

  /// ══════════════════════════════════════════════════════════════
  /// SELECCIÓN DINÁMICA DE LETRIS
  /// ══════════════════════════════════════════════════════════════

  /// LETRI especial para logros épicos (25+ palabras, primera jugada perfecta)
  static MascotMood _getEpicMood() {
    final random = Random();
    final epics = [
      MascotMood.champion,
      MascotMood.superhero,
      MascotMood.fire,
      MascotMood.rockstar,
      MascotMood.wizard,
    ];
    return epics[random.nextInt(epics.length)];
  }

  /// LETRI de celebración (20+ palabras)
  static MascotMood _getCelebrationMood() {
    final random = Random();
    final celebrations = [
      MascotMood.party,
      MascotMood.champion,
      MascotMood.fire,
      MascotMood.excited,
      MascotMood.rockstar,
    ];
    return celebrations[random.nextInt(celebrations.length)];
  }

  /// LETRI de éxito con variedad (15+ palabras, Daily Challenge éxito)
  static MascotMood _getRandomSuccessMood(GameLanguage? language) {
    final random = Random();
    
    // 30% probabilidad: Usar LETRI del país del usuario
    if (language != null && random.nextDouble() < 0.3) {
      final countryMood = _getCountryMood(language);
      if (countryMood != null) return countryMood;
    }
    
    // 20% probabilidad: Usar LETRI de fecha especial
    if (random.nextDouble() < 0.2) {
      final seasonalMood = _getSeasonalMood();
      if (seasonalMood != null) return seasonalMood;
    }
    
    // 50% probabilidad: LETRIs variados positivos
    final successMoods = [
      MascotMood.happy,
      MascotMood.excited,
      MascotMood.party,
      MascotMood.artist,
      MascotMood.music,
      MascotMood.scientist,
      MascotMood.detective,
      MascotMood.builder,
      MascotMood.chef,
      MascotMood.sports,
    ];
    return successMoods[random.nextInt(successMoods.length)];
  }

  /// LETRI especial para primera jugada perfecta
  static MascotMood _getSpecialSuccessMood(GameLanguage? language) {
    final random = Random();
    
    // 40% probabilidad: Usar LETRI del país
    if (language != null && random.nextDouble() < 0.4) {
      final countryMood = _getCountryMood(language);
      if (countryMood != null) return countryMood;
    }
    
    // 60% probabilidad: LETRI épico
    return _getEpicMood();
  }

  /// LETRI positivo neutral (10-14 palabras)
  static MascotMood _getGoodMood() {
    final random = Random();
    final goodMoods = [
      MascotMood.good,
      MascotMood.thinking,
      MascotMood.teacher,
      MascotMood.scientist,
      MascotMood.builder,
    ];
    return goodMoods[random.nextInt(goodMoods.length)];
  }

  /// ══════════════════════════════════════════════════════════════
  /// LETRIS POR PAÍS
  /// ══════════════════════════════════════════════════════════════

  static MascotMood? _getCountryMood(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return MascotMood.spain;
      case GameLanguage.enUS:
        return MascotMood.usa;
      case GameLanguage.enGB:
        return MascotMood.uk;
      case GameLanguage.fr:
        return MascotMood.france;
      case GameLanguage.de:
        return MascotMood.germany;
      case GameLanguage.it:
        return MascotMood.italy;
      case GameLanguage.ptBR:
        return MascotMood.brazil;
      case GameLanguage.ptPT:
        return MascotMood.portugal;
      case GameLanguage.nl:
        return MascotMood.netherlands;
      case GameLanguage.id:
        return MascotMood.indonesia;
      case GameLanguage.tr:
        return MascotMood.turkey;
      case GameLanguage.pl:
        return MascotMood.poland;
    }
  }

  /// ══════════════════════════════════════════════════════════════
  /// LETRIS POR FECHA/ESTACIÓN
  /// ══════════════════════════════════════════════════════════════

  /// Devuelve la mascota estacional/festiva actual. Pública para uso
  /// en pantallas que no pasan por getDailyChallengeData/getPracticeData.
  static MascotMood getSeasonalMascot() {
    return _getSeasonalMood() ?? MascotMood.happy;
  }

  /// Devuelve la mascota para el dialog de logro desbloqueado.
  /// Usa celebración épica con pequeño porcentaje estacional.
  static MascotMood getAchievementMood() {
    final random = Random();
    // 20% probabilidad de mostrar mascota de fecha especial
    if (random.nextDouble() < 0.2) {
      final seasonal = _getSeasonalMood();
      if (seasonal != null) return seasonal;
    }
    return _getEpicMood();
  }

  /// Devuelve la mascota para la pantalla de upgrade/premium.
  /// Usa mascota feliz con variación estacional y especial.
  static MascotMood getUpgradeScreenMascot() {
    final random = Random();
    // 30% probabilidad de mascota estacional
    if (random.nextDouble() < 0.3) {
      final seasonal = _getSeasonalMood();
      if (seasonal != null) return seasonal;
    }
    final upgradeMoods = [
      MascotMood.happy,
      MascotMood.excited,
      MascotMood.champion,
      MascotMood.rockstar,
      MascotMood.superhero,
      MascotMood.wizard,
      MascotMood.party,
    ];
    return upgradeMoods[random.nextInt(upgradeMoods.length)];
  }

  static MascotMood? _getSeasonalMood() {
    final now = DateTime.now();
    final month = now.month;
    final day = now.day;

    // ── Fechas especiales (ventanas amplias) ──────────────────────────────

    // Navidad: 20-26 dic
    if (month == 12 && day >= 20 && day <= 26) {
      return MascotMood.christmas;
    }
    // Año Nuevo: 27 dic – 3 ene
    if ((month == 12 && day >= 27) || (month == 1 && day <= 3)) {
      return MascotMood.newyear;
    }
    // Reyes / Epifanía: 4-6 ene (mercado hispano/luso)
    if (month == 1 && day >= 4 && day <= 6) {
      return MascotMood.party;
    }
    // San Valentín: 12-14 feb
    if (month == 2 && day >= 12 && day <= 14) {
      return MascotMood.valentine;
    }
    // Carnaval: 22-28 feb (ventana fija; en años no bisiestos es correcto)
    if (month == 2 && day >= 22 && day <= 28) {
      return MascotMood.rainbow;
    }
    // Día del Libro (World Book Day): 23 abr ±2 días — perfecto para un juego de palabras
    if (month == 4 && day >= 21 && day <= 25) {
      return MascotMood.wizard;
    }
    // Halloween: 28-31 oct
    if (month == 10 && day >= 28 && day <= 31) {
      return MascotMood.halloween;
    }
    // Día de los Muertos: 1-2 nov (mercado hispano)
    if (month == 11 && day <= 2) {
      return MascotMood.halloween;
    }

    // ── Estaciones (hemisferio norte) ──────────────────────────────────────
    if (month >= 3 && month <= 5) {
      return MascotMood.spring;
    } else if (month >= 6 && month <= 8) {
      return MascotMood.summer;
    } else if (month >= 9 && month <= 11) {
      return MascotMood.autumn;
    } else {
      return MascotMood.winter; // dic, ene, feb
    }
  }

  /// ══════════════════════════════════════════════════════════════
  /// FRASES ALEATORIAS
  /// ══════════════════════════════════════════════════════════════

  /// Obtener frase aleatoria de éxito (1-50)
  static String _getRandomSuccessPhrase(AppLocalizations l10n) {
    final random = Random();
    final index = random.nextInt(50) + 1; // 1 a 50
    return l10n.translate('motivationSuccess$index');
  }

  /// Obtener frase aleatoria de fallo (1-50)
  static String _getRandomFailurePhrase(AppLocalizations l10n) {
    final random = Random();
    final index = random.nextInt(50) + 1; // 1 a 50
    return l10n.translate('motivationFailure$index');
  }
}

/// Modelo de datos de mascota
class MascotData {
  final MascotMood mood;
  final String phrase;

  MascotData({
    required this.mood,
    required this.phrase,
  });
}