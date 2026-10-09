import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/models/game_room.dart';
import 'package:letrixa/services/dictionary_service.dart';
import 'package:letrixa/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Calidad de los diccionarios frente al tablero (auditoría 2026-10-09, tras una
// reseña de 1★ en francés: "les vrais mots ne sont pas valides"). Se vigila:
//   1. Formas reales comunes (plurales, conjugaciones): FR y ES solo traían
//      lemas; TR había fusionado İ/I al pasar a mayúsculas.
//   2. Que (casi) todo el diccionario se pueda formar con el tablero: FR tenía
//      un 37 % de palabras con acentos que el tablero no tiene.
//   3. Que ninguna ficha del tablero sea inútil: DE sacaba Ä Ö Ü y PT Ã Ç Õ,
//      que sus diccionarios no usan nunca.
const _common = {
  GameLanguage.fr: 'ECOLE PERE ETE TRES COEUR MAISONS CHATS YEUX PAYS MANGE '
      'MANGEONS MANGENT SONT AVEZ ETAIT',
  GameLanguage.es: 'CASAS PERROS NIÑOS AÑOS ARBOLES CANCIONES LUCES VECES '
      'HABLO HABLAS HABLAN COMES TIENES TENEMOS JUEGAS DIJO',
  GameLanguage.tr: 'KEDİ KEDİLER KİTAP KİTAPLAR GELDİ YEDİ EVLER KÖPEK '
      'ÇOCUK GÜZEL IŞIK KIRMIZI BALIK',
  GameLanguage.de: 'HAUS HUNDE KATZEN GEHT GING GEGANGEN SCHON MUDE GRUN '
      'KINDER MACHT WAREN',
  GameLanguage.ptBR: 'CASAS GATOS COMEMOS COMEU FALAM SOMOS FORAM MAE MAO '
      'CORACAO NAO VERMELHA',
  GameLanguage.enGB: 'HOUSES DOGS ATE EATEN WALKED RUNNING CHILDREN MICE '
      'WENT WERE BIGGER CITIES',
  GameLanguage.it: 'CASE CANI GATTI MANGIO MANGIAMO MANGIATO SONO SIAMO '
      'ROSSI LIBRI UOMINI',
  GameLanguage.nl: 'HUIZEN HONDEN KATTEN LOOPT LIEP GELOPEN ZIJN WAREN '
      'BOEKEN KINDEREN',
  GameLanguage.pl: 'DOMY KOTY JESZ JEMY JEDZĄ IDZIE JESTEM KSIĄŻKI DZIECI',
  GameLanguage.id: 'RUMAH MAKANAN DIMAKAN MEMAKAN BERMAIN MEMBACA MEREKA',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  for (final entry in _common.entries) {
    final lang = entry.key;
    test('${lang.name}: formas comunes, formables y sin fichas muertas', () async {
      final all = await DictionaryService.getAllWords(lang);

      final missing = entry.value
          .split(' ')
          .where((w) => !DictionaryService.isValidWord(w, lang))
          .toList();
      expect(missing, isEmpty, reason: 'faltan palabras reales');

      final letters = LetterDistribution.getLettersForLanguage(lang).keys.toSet();
      final impossible =
          all.where((w) => w.split('').any((c) => !letters.contains(c))).length;
      expect(impossible, lessThan(all.length * 0.05),
          reason: 'demasiadas palabras imposibles con este tablero');

      final used = {for (final w in all) ...w.split('')};
      expect(letters.difference(used), isEmpty,
          reason: 'fichas del tablero que ninguna palabra usa');
    });
  }
}
