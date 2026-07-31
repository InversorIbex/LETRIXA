import 'dart:math' as math;

/// Estimación EN CLIENTE del ELO resultante de una partida de emparejamiento.
///
/// Sirve para enseñar el nuevo ELO AL INSTANTE al terminar, sin esperar a que el
/// servidor registre la partida (que puede tardar un segundo o no llegar si no
/// hay conexión). Reproduce la fórmula oficial de las migraciones 032/044.
///
/// El servidor sigue siendo la AUTORIDAD: en cuanto responde, su resultado real
/// reemplaza a esta estimación (ver GameProvider._reportRankedMatch). La
/// estimación NO modela los frenos anti-abuso (tope diario de 30 partidas,
/// farmeo del mismo rival) porque solo el servidor los conoce; en esos casos el
/// delta real será 0 y se corregirá al reconciliar.
class EloEstimator {
  /// ELO mínimo: por debajo no se cae. Debe coincidir con elo_floor() (032).
  static const int floor = 100;

  /// Multiplicador por número de rondas (suelo suave): 1→0.6, 2→0.7, 3→0.8,
  /// 4→0.9, 5→1.0. DEBE coincidir con elo_rounds_multiplier() de la migración
  /// 044; si se cambia una, hay que cambiar la otra o la estimación divergirá
  /// del valor real.
  static double roundsMultiplier(int rounds) {
    final r = rounds.clamp(1, 5);
    return 0.6 + 0.1 * (r - 1);
  }

  /// Probabilidad esperada de que `elo` gane a `opp` (fórmula ELO estándar).
  static double _expected(int elo, int opp) =>
      1.0 / (1.0 + math.pow(10.0, (opp - elo) / 400.0));

  /// Delta de ELO estimado para el jugador local tras la partida.
  ///
  /// K = 40 en calibración (menos de 10 partidas puntuadas), 32 después; ambos
  /// escalados por [rounds]. Aplica el suelo igual que el servidor.
  static int estimateDelta({
    required int myElo,
    required int opponentElo,
    required int myMatches,
    required int myScore,
    required int opponentScore,
    required int rounds,
  }) {
    final double s = myScore > opponentScore
        ? 1.0
        : (myScore < opponentScore ? 0.0 : 0.5);
    final int k = myMatches < 10 ? 40 : 32;
    final double raw =
        k * roundsMultiplier(rounds) * (s - _expected(myElo, opponentElo));
    final int delta = raw.round();
    final int newElo = math.max(myElo + delta, floor);
    return newElo - myElo; // delta real tras aplicar el suelo
  }
}
