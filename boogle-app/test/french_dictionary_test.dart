import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/models/game_room.dart';
import 'package:letrixa/services/dictionary_service.dart';
import 'package:letrixa/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Reseña de 1 estrella (2026-10): "les vrais mots ne sont pas valides". El
// diccionario francés traía los acentos (el tablero no los tiene: ÉCOLE no se
// podía formar) y solo lemas (sin plurales ni conjugaciones). Esto lo blinda.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await DictionaryService.initializeLanguage(GameLanguage.fr);
  });

  test('palabras reales con acento, plurales y conjugaciones son válidas', () {
    const words = [
      'ECOLE', 'PERE', 'MERE', 'FRERE', 'ETE', 'TRES', 'ELEVE', 'COEUR',
      'MAISONS', 'CHATS', 'ARBRES', 'ROSES', 'YEUX', 'PAYS',
      'MANGE', 'MANGES', 'MANGEONS', 'MANGEZ', 'MANGENT', 'SONT', 'AVEZ', 'ETAIT',
    ];
    final missing =
        words.where((w) => !DictionaryService.isValidWord(w, GameLanguage.fr));
    expect(missing, isEmpty);
  });

  test('todas las palabras se pueden formar con las letras del tablero', () async {
    final letters =
        LetterDistribution.getLettersForLanguage(GameLanguage.fr).keys.toSet();
    final all = await DictionaryService.getAllWords(GameLanguage.fr);
    final impossible =
        all.where((w) => w.split('').any((c) => !letters.contains(c))).toList();
    // K y W no están en el tablero francés a propósito (muy raras): se tolera
    // solo ese residuo, nunca acentos.
    expect(impossible.where((w) => RegExp('[^A-Z]').hasMatch(w)), isEmpty);
    expect(impossible.length, lessThan(all.length * 0.01));
  });
}
