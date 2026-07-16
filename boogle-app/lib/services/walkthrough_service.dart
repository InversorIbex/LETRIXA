// services/walkthrough_service.dart — Recorrido guiado de la primera instalación.
//
// El tutorial (TutorialScreen) explica las REGLAS; esto enseña la APP: lleva al
// jugador de la mano por los cuatro sitios donde va a pasar su tiempo —partida
// individual, reto diario, partida contra bot, logros y perfil— señalando con
// una burbuja dónde tiene que pulsar en cada paso.
//
// Solo lo ven las instalaciones NUEVAS: el "pendiente" lo enciende
// TutorialService.completeTutorial(), que un usuario que ya tenía la app no
// vuelve a ejecutar nunca. Así una actualización no le lanza un tour a alguien
// que lleva meses jugando.
import 'package:shared_preferences/shared_preferences.dart';

/// Los 5 pasos del recorrido, en orden.
enum WalkthroughStep {
  singlePlayer,
  dailyChallenge,
  botMatch,
  multiplayer,
  achievements,
  profile;

  bool get isLast => index == WalkthroughStep.values.length - 1;

  WalkthroughStep? get next =>
      isLast ? null : WalkthroughStep.values[index + 1];
}

class WalkthroughService {
  static const String _pendingKey = 'walkthrough_pending';
  static const String _completedKey = 'walkthrough_completed';
  static const String _stepKey = 'walkthrough_step';

  static int get totalSteps => WalkthroughStep.values.length;

  /// Deja el recorrido armado. Lo llama TutorialService al terminar el tutorial.
  static Future<void> markPending() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_completedKey) ?? false) return; // ya lo hizo una vez
    await prefs.setBool(_pendingKey, true);
    await prefs.setInt(_stepKey, 0);
  }

  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getBool(_pendingKey) ?? false;
    final completed = prefs.getBool(_completedKey) ?? false;
    return pending && !completed;
  }

  /// Paso por el que iba (sobrevive a que cierre la app a mitad del tour).
  static Future<WalkthroughStep> currentStep() async {
    final prefs = await SharedPreferences.getInstance();
    final i = prefs.getInt(_stepKey) ?? 0;
    if (i < 0 || i >= WalkthroughStep.values.length) {
      return WalkthroughStep.singlePlayer;
    }
    return WalkthroughStep.values[i];
  }

  static Future<void> saveStep(WalkthroughStep step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_stepKey, step.index);
  }

  /// Terminado o saltado: en ambos casos no se vuelve a mostrar.
  static Future<void> complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
    await prefs.setBool(_pendingKey, false);
  }

  /// Para pruebas: vuelve a dejarlo armado desde el paso 1.
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, false);
    await prefs.setBool(_pendingKey, true);
    await prefs.setInt(_stepKey, 0);
  }
}
