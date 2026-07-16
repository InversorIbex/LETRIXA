import 'package:shared_preferences/shared_preferences.dart';

import 'walkthrough_service.dart';

class TutorialService {
  static const String _tutorialCompletedKey = 'tutorial_completed';

  /// Verifica si el usuario ya completó el tutorial
  static Future<bool> shouldShowTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_tutorialCompletedKey) ?? false);
  }

  /// Marca el tutorial como completado
  ///
  /// Y arma el recorrido guiado: salir del tutorial es exactamente el momento en
  /// que el jugador llega al Home por primera vez sin saber qué tocar.
  /// WalkthroughService.markPending() no hace nada si el recorrido ya se hizo
  /// una vez, así que rehacer el tutorial desde Ajustes no lo repite.
  static Future<void> completeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tutorialCompletedKey, true);
    await WalkthroughService.markPending();
  }

  /// Resetea el tutorial (para pruebas o si el usuario quiere verlo de nuevo)
  static Future<void> resetTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tutorialCompletedKey);
  }
}