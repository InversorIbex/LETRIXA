/// Modos de juego disponibles
enum GameMode {
  multiplayer,  // Multijugador (por defecto)
  practice,    // Práctica (solo)
  dailyChallenge, // Desafío diario
}

/// Dificultad del juego
enum GameDifficulty {
  easy,    // Fácil: más tiempo, palabras más comunes
  normal,  // Normal: tiempo estándar
  hard,    // Difícil: menos tiempo, palabras más complejas
}

/// Configuración de dificultad
class DifficultyConfig {
  final int timeMultiplier; // Multiplicador de tiempo (1.0 = normal, 1.5 = fácil, 0.7 = difícil)
  final double commonWordBonus; // Bonus para palabras comunes
  
  const DifficultyConfig({
    required this.timeMultiplier,
    required this.commonWordBonus,
  });
  
  static const Map<GameDifficulty, DifficultyConfig> configs = {
    GameDifficulty.easy: DifficultyConfig(
      timeMultiplier: 150, // 50% más tiempo
      commonWordBonus: 1.2, // 20% bonus
    ),
    GameDifficulty.normal: DifficultyConfig(
      timeMultiplier: 100, // Tiempo normal
      commonWordBonus: 1.0, // Sin bonus
    ),
    GameDifficulty.hard: DifficultyConfig(
      timeMultiplier: 70, // 30% menos tiempo
      commonWordBonus: 0.8, // Penalización
    ),
  };
}






