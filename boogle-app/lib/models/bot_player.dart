// models/bot_player.dart
// Modelo de los oponentes BOT del modo "Multijugador vs BOT" (estilo Chess).
// Define los niveles, el roster fijo de bots y el cálculo de estrellas.
//
// El comportamiento (a qué velocidad "encuentra" palabras cada bot) lo consume
// BotEngine a partir de los parámetros de tuning de cada BotLevel.

import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/bot_names.dart';
import 'game_room.dart';

/// Nivel de dificultad del bot.
enum BotLevel { easy, medium, hard, expert }

/// Parámetros que controlan el "cerebro" de un nivel de bot.
///
/// El bot no piensa: BotEngine pre-calcula todas las palabras del tablero (en
/// un isolate, sin bloquear la UI) y va revelándolas con el ritmo y los límites
/// de aquí. Cuanto más bajo el nivel, más lento y con palabras más cortas.
class BotTuning {
  /// Palabras que el bot encuentra por minuto (ritmo medio entre hallazgos).
  final double wordsPerMinute;

  /// Longitud máxima de palabra que el bot llega a encontrar.
  final int maxWordLength;

  /// Fracción del total de palabras del tablero que el bot llegaría a
  /// encontrar si tuviese tiempo infinito (0..1). Limita su techo.
  final double coverage;

  const BotTuning({
    required this.wordsPerMinute,
    required this.maxWordLength,
    required this.coverage,
  });
}

/// Un oponente bot concreto.
class BotPlayer {
  final String id;
  final String name;
  final String avatarAsset;
  final BotLevel level;

  /// Si es true, solo los usuarios premium pueden jugar contra él (candado).
  final bool premiumLocked;

  const BotPlayer({
    required this.id,
    required this.name,
    required this.avatarAsset,
    required this.level,
    this.premiumLocked = false,
  });

  BotTuning get tuning => tuningForLevel(level);

  /// Nombre localizado del bot según el idioma de la app. Los bots del
  /// emparejamiento no tienen traducción (su nombre ya es un nombre de persona):
  /// para ellos vale el que traen puesto.
  String localizedName(GameLanguage language) =>
      BotNames.of(id, language, fallback: name);

  /// Color representativo del nivel (para tarjetas / acentos en la UI).
  Color get levelColor {
    switch (level) {
      case BotLevel.easy:
        return AppColors.secondary; // lima
      case BotLevel.medium:
        return AppColors.primary; // teal
      case BotLevel.hard:
        return AppColors.accent; // morado
      case BotLevel.expert:
        return const Color(0xFFFFD54F); // dorado
    }
  }

  /// Etiqueta legible del nivel.
  String get levelLabel {
    switch (level) {
      case BotLevel.easy:
        return 'Fácil';
      case BotLevel.medium:
        return 'Intermedio';
      case BotLevel.hard:
        return 'Avanzado';
      case BotLevel.expert:
        return 'Experto';
    }
  }

  // --------------------------------------------------------------------------
  // Tuning por nivel
  // --------------------------------------------------------------------------
  // Calibrado con simulación sobre tableros y diccionario reales (jun 2026) para
  // que el ritmo sea HUMANO: el cuello de botella real de un jugador es el
  // tiempo físico de seleccionar cada palabra, así que `wordsPerMinute` se
  // mantiene en valores que una persona puede igualar. Puntuación final típica
  // en una partida de 3 min (media 4x4 / 5x5 / 6x6):
  //   fácil ≈18, intermedio ≈42, avanzado ≈58-70, experto ≈90-122 (máx ~148).
  // (El orden de revelado lo decide BotEngine: aleatorio en fácil/intermedio/
  // avanzado y aleatorio sesgado a palabras largas SOLO en experto, siempre
  // repartido en el tiempo para que nunca vuelque las mejores palabras de golpe.)
  static BotTuning tuningForLevel(BotLevel level) {
    switch (level) {
      case BotLevel.easy:
        // Muy lento, solo palabras cortas: batible por un jugador casual.
        return const BotTuning(
            wordsPerMinute: 3, maxWordLength: 4, coverage: 0.5);
      case BotLevel.medium:
        return const BotTuning(
            wordsPerMinute: 5, maxWordLength: 5, coverage: 0.6);
      case BotLevel.hard:
        return const BotTuning(
            wordsPerMinute: 7, maxWordLength: 6, coverage: 0.7);
      case BotLevel.expert:
        // Palabras largas y buen ritmo. Difícil pero humanamente batible.
        return const BotTuning(
            wordsPerMinute: 9, maxWordLength: 7, coverage: 0.8);
    }
  }

  // --------------------------------------------------------------------------
  // Roster fijo: 5 fácil + 5 intermedio + 4 avanzado + 3 experto = 17 bots.
  // `name` es el nombre por defecto (es) — la UI usa localizedName(language)
  // (ver utils/bot_names.dart). Premium (candado) = los últimos de cada nivel:
  // easy 4-5, medium 4-5, hard 3-4, expert 3 = 7 con candado.
  // Los avatarAsset apuntan a assets/images/bots/ (ver pubspec.yaml).
  // --------------------------------------------------------------------------
  static const List<BotPlayer> roster = [
    // ── Fácil ──
    BotPlayer(
      id: 'bot_easy_1',
      name: 'Garabato',
      avatarAsset: 'assets/images/bots/bot_easy_1.webp',
      level: BotLevel.easy,
    ),
    BotPlayer(
      id: 'bot_easy_2',
      name: 'Letril',
      avatarAsset: 'assets/images/bots/bot_easy_2.webp',
      level: BotLevel.easy,
    ),
    BotPlayer(
      id: 'bot_easy_3',
      name: 'Eco',
      avatarAsset: 'assets/images/bots/bot_easy_3.webp',
      level: BotLevel.easy,
    ),
    BotPlayer(
      id: 'bot_easy_4',
      name: 'Jane',
      avatarAsset: 'assets/images/bots/bot_easy_4.webp',
      level: BotLevel.easy,
      premiumLocked: true,
    ),
    BotPlayer(
      id: 'bot_easy_5',
      name: 'Twain',
      avatarAsset: 'assets/images/bots/bot_easy_5.webp',
      level: BotLevel.easy,
      premiumLocked: true,
    ),
    // ── Intermedio ──
    BotPlayer(
      id: 'bot_medium_1',
      name: 'Lexar',
      avatarAsset: 'assets/images/bots/bot_medium_1.webp',
      level: BotLevel.medium,
    ),
    BotPlayer(
      id: 'bot_medium_2',
      name: 'Palabria',
      avatarAsset: 'assets/images/bots/bot_medium_2.webp',
      level: BotLevel.medium,
    ),
    BotPlayer(
      id: 'bot_medium_3',
      name: 'Plumario',
      avatarAsset: 'assets/images/bots/bot_medium_3.webp',
      level: BotLevel.medium,
    ),
    BotPlayer(
      id: 'bot_medium_4',
      name: 'El Tejedor',
      avatarAsset: 'assets/images/bots/bot_medium_4.webp',
      level: BotLevel.medium,
      premiumLocked: true,
    ),
    BotPlayer(
      id: 'bot_medium_5',
      name: 'Narrus',
      avatarAsset: 'assets/images/bots/bot_medium_5.webp',
      level: BotLevel.medium,
      premiumLocked: true,
    ),
    // ── Avanzado ──
    BotPlayer(
      id: 'bot_hard_1',
      name: 'Poe',
      avatarAsset: 'assets/images/bots/bot_hard_1.webp',
      level: BotLevel.hard,
    ),
    BotPlayer(
      id: 'bot_hard_2',
      name: 'El Aleph',
      avatarAsset: 'assets/images/bots/bot_hard_2.webp',
      level: BotLevel.hard,
    ),
    BotPlayer(
      id: 'bot_hard_3',
      name: 'Lord Quill',
      avatarAsset: 'assets/images/bots/bot_hard_3.webp',
      level: BotLevel.hard,
      premiumLocked: true,
    ),
    BotPlayer(
      id: 'bot_hard_4',
      name: 'Versaria',
      avatarAsset: 'assets/images/bots/bot_hard_4.webp',
      level: BotLevel.hard,
      premiumLocked: true,
    ),
    // ── Experto ──
    BotPlayer(
      id: 'bot_expert_1',
      name: 'El Peregrino',
      avatarAsset: 'assets/images/bots/bot_expert_1.webp',
      level: BotLevel.expert,
    ),
    BotPlayer(
      id: 'bot_expert_2',
      name: 'Goethe',
      avatarAsset: 'assets/images/bots/bot_expert_2.webp',
      level: BotLevel.expert,
    ),
    BotPlayer(
      id: 'bot_expert_3',
      name: 'La Musa',
      avatarAsset: 'assets/images/bots/bot_expert_3.webp',
      level: BotLevel.expert,
      premiumLocked: true,
    ),
  ];

  static List<BotPlayer> byLevel(BotLevel level) =>
      roster.where((b) => b.level == level).toList();

  // --------------------------------------------------------------------------
  // Estrellas (0..3) según el resultado de la partida frente al bot.
  // 0 = derrota; 1 = victoria ajustada; 2/3 = victoria con margen.
  // El margen se mide como (humano - bot) / max(bot, 1).
  // --------------------------------------------------------------------------
  static int starsFor({required int humanScore, required int botScore}) {
    if (humanScore <= botScore) return 0;
    final margin = (humanScore - botScore) / (botScore <= 0 ? 1 : botScore);
    if (margin >= 0.60) return 3;
    if (margin >= 0.30) return 2;
    return 1;
  }
}
