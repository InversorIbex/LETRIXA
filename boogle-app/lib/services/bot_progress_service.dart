// services/bot_progress_service.dart
// Persiste el MEJOR resultado (estrellas 0-3) del jugador contra cada bot,
// en SharedPreferences. Lo usa la pantalla de selección de bots y, en la
// fase de partida, para registrar el resultado y evaluar logros.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Nivel de combate del jugador frente a UN bot concreto, derivado de los
/// "puntos de combate" acumulados contra él. Niveles 1..[maxLevel].
class BotBattleLevel {
  /// Nivel máximo alcanzable contra un bot.
  static const int maxLevel = 100;

  final int level; // 1..maxLevel
  final int totalPoints; // puntos de combate acumulados
  final int pointsIntoLevel; // puntos ya logrados dentro del nivel actual
  final int pointsForLevel; // puntos que cuesta completar el nivel actual

  const BotBattleLevel({
    required this.level,
    required this.totalPoints,
    required this.pointsIntoLevel,
    required this.pointsForLevel,
  });

  bool get isMax => level >= maxLevel;

  /// Progreso 0..1 dentro del nivel actual (1.0 si es nivel máximo).
  double get progress =>
      isMax ? 1.0 : (pointsForLevel == 0 ? 0.0 : pointsIntoLevel / pointsForLevel);

  /// Puntos que faltan para subir al siguiente nivel (0 si es máximo).
  int get pointsToNext => isMax ? 0 : pointsForLevel - pointsIntoLevel;

  /// Coste en puntos para SUBIR desde [level] al siguiente.
  /// Curva creciente: nivel 1→2 cuesta 50, y cada nivel +10 más.
  /// Total para llegar a nivel 100 ≈ 53.460 pts ("miles y miles").
  static int costToAdvanceFrom(int level) => 50 + (level - 1) * 10;

  /// Calcula el nivel a partir de los puntos de combate acumulados.
  static BotBattleLevel fromPoints(int points) {
    int level = 1;
    int remaining = points < 0 ? 0 : points;
    int step = costToAdvanceFrom(level);
    while (level < maxLevel && remaining >= step) {
      remaining -= step;
      level++;
      step = costToAdvanceFrom(level);
    }
    return BotBattleLevel(
      level: level,
      totalPoints: points < 0 ? 0 : points,
      pointsIntoLevel: level >= maxLevel ? 0 : remaining,
      pointsForLevel: level >= maxLevel ? 0 : step,
    );
  }

  /// Puntos de combate que otorga UNA partida según su resultado.
  /// Las victorias dan el grueso (escalado por estrellas); empate y derrota
  /// dan algo para que jugar siempre aporte progreso.
  static int pointsForResult(
      {required bool won, required bool draw, required int stars}) {
    if (won) return 20 + stars * 10; // 1★=30, 2★=40, 3★=50
    if (draw) return 10;
    return 5;
  }
}

class BotProgressService {
  static const _key = 'bot_stars'; // JSON { botId: stars }
  static const _winsKey = 'bot_total_wins'; // nº total de partidas ganadas a bots
  static const _playedKey = 'bot_played'; // JSON { botId: partidas jugadas }
  static const _winsPerBotKey = 'bot_wins_by'; // JSON { botId: partidas ganadas }
  static const _pointsKey = 'bot_points'; // JSON { botId: puntos de combate }

  /// Mapa botId → mejores estrellas conseguidas (0-3).
  static Future<Map<String, int>> getAll() async {
    return _readMap(_key);
  }

  /// Mapa botId → nº de partidas jugadas contra ese bot.
  static Future<Map<String, int>> getPlayed() async => _readMap(_playedKey);

  /// Mapa botId → nº de partidas ganadas a ese bot.
  static Future<Map<String, int>> getWinsByBot() async =>
      _readMap(_winsPerBotKey);

  /// Mapa botId → puntos de combate acumulados contra ese bot.
  static Future<Map<String, int>> getPoints() async => _readMap(_pointsKey);

  /// Nivel de combate del jugador frente a [botId].
  static Future<BotBattleLevel> levelFor(String botId) async =>
      BotBattleLevel.fromPoints((await getPoints())[botId] ?? 0);

  /// Suma [pts] puntos de combate contra [botId] y devuelve el nuevo total.
  static Future<int> addBattlePoints(String botId, int pts) async {
    final prefs = await SharedPreferences.getInstance();
    final points = await getPoints();
    final next = (points[botId] ?? 0) + pts;
    points[botId] = next;
    await prefs.setString(_pointsKey, jsonEncode(points));
    return next;
  }

  static Future<Map<String, int>> _readMap(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return m.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  static Future<int> starsFor(String botId) async =>
      (await getAll())[botId] ?? 0;

  /// Estrellas totales acumuladas (para logros / cabecera).
  static Future<int> totalStars() async =>
      (await getAll()).values.fold<int>(0, (a, b) => a + b);

  /// Nº de bots distintos derrotados (≥1 estrella).
  static Future<int> defeatedCount() async =>
      (await getAll()).values.where((s) => s > 0).length;

  /// Registra el resultado de UNA partida contra un bot:
  ///  - suma 1 a las partidas jugadas contra ese bot,
  ///  - si [won], suma 1 a las partidas ganadas a ese bot,
  ///  - conserva siempre el MEJOR récord de estrellas (0-3).
  /// Devuelve true si mejoró el récord de estrellas.
  static Future<bool> recordResult(
      String botId, int stars, {required bool won}) async {
    final prefs = await SharedPreferences.getInstance();

    // Partidas jugadas.
    final played = await getPlayed();
    played[botId] = (played[botId] ?? 0) + 1;
    await prefs.setString(_playedKey, jsonEncode(played));

    // Partidas ganadas a este bot.
    if (won) {
      final wins = await getWinsByBot();
      wins[botId] = (wins[botId] ?? 0) + 1;
      await prefs.setString(_winsPerBotKey, jsonEncode(wins));
    }

    // Mejor récord de estrellas.
    final all = await getAll();
    final prev = all[botId] ?? 0;
    if (stars <= prev) return false;
    all[botId] = stars;
    await prefs.setString(_key, jsonEncode(all));
    return true;
  }

  /// Nº total de partidas ganadas a bots (cuenta cada victoria, no únicos).
  static Future<int> totalWins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_winsKey) ?? 0;
  }

  /// Suma 1 a las victorias totales contra bots y devuelve el nuevo total.
  static Future<int> incrementWins() async {
    final prefs = await SharedPreferences.getInstance();
    final next = (prefs.getInt(_winsKey) ?? 0) + 1;
    await prefs.setInt(_winsKey, next);
    return next;
  }
}
