// utils/bot_names.dart
// Nombres LOCALIZADOS de cada bot. Código base 'en' cubre en_US/en_GB y 'pt'
// cubre pt_BR/pt_PT.
//
//   BotNames.of('bot_easy_1', language)  →  "Garabato" / "Scribble" / ...

import '../models/game_room.dart';

class BotNames {
  static String _base(GameLanguage l) {
    switch (l) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.it:
        return 'it';
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return 'pt';
      case GameLanguage.nl:
        return 'nl';
      case GameLanguage.id:
        return 'id';
      case GameLanguage.tr:
        return 'tr';
      case GameLanguage.pl:
        return 'pl';
    }
  }

  /// Nombre del bot en el idioma dado (cae a inglés y, en último término, al id).
  /// [fallback] es el nombre que trae el propio bot. Importa: los bots del
  /// EMPAREJAMIENTO no están en este mapa (viven en `bot_profiles`, con nombre
  /// de persona ya generado por el servidor), así que sin fallback acabarían
  /// mostrando su id crudo ("bot_es_014") al jugador.
  static String of(String botId, GameLanguage language, {String? fallback}) {
    final m = _names[_base(language)] ?? _names['en']!;
    return m[botId] ?? _names['en']![botId] ?? fallback ?? botId;
  }

  static const Map<String, Map<String, String>> _names = {
    'es': {
      'bot_easy_1': 'Garabato',
      'bot_easy_2': 'Letril',
      'bot_easy_3': 'Eco',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Plumario',
      'bot_medium_4': 'El Tejedor',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'El Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'El Peregrino',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'La Musa',
    },
    'en': {
      'bot_easy_1': 'Scribble',
      'bot_easy_2': 'Letterling',
      'bot_easy_3': 'Echo',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Quill',
      'bot_medium_4': 'The Weaver',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'The Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'The Pilgrim',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'The Muse',
    },
    'fr': {
      'bot_easy_1': 'Gribouillis',
      'bot_easy_2': 'Lettril',
      'bot_easy_3': 'Écho',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Plumaire',
      'bot_medium_4': 'Le Tisseur',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'L\'Aleph',
      'bot_hard_3': 'Lord Plume',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Le Pèlerin',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'La Muse',
    },
    'de': {
      'bot_easy_1': 'Kritzel',
      'bot_easy_2': 'Buchstabenfreund',
      'bot_easy_3': 'Echo',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Federling',
      'bot_medium_4': 'Der Weber',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'Der Aleph',
      'bot_hard_3': 'Lord Feder',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Der Pilger',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'Die Muse',
    },
    'it': {
      'bot_easy_1': 'Scarabocchio',
      'bot_easy_2': 'Letterino',
      'bot_easy_3': 'Eco',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Pennino',
      'bot_medium_4': 'Il Tessitore',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'L\'Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Il Pellegrino',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'La Musa',
    },
    'pt': {
      'bot_easy_1': 'Rabisco',
      'bot_easy_2': 'Letril',
      'bot_easy_3': 'Eco',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Plumário',
      'bot_medium_4': 'O Tecelão',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'O Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'O Peregrino',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'A Musa',
    },
    'nl': {
      'bot_easy_1': 'Krabbel',
      'bot_easy_2': 'Lettertje',
      'bot_easy_3': 'Echo',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Veerpen',
      'bot_medium_4': 'De Wever',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'De Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'De Pelgrim',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'De Muze',
    },
    'id': {
      'bot_easy_1': 'Coretan',
      'bot_easy_2': 'Si Huruf',
      'bot_easy_3': 'Gema',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Pena',
      'bot_medium_4': 'Sang Penenun',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'Sang Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Sang Peziarah',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'Sang Muse',
    },
    'tr': {
      'bot_easy_1': 'Karalama',
      'bot_easy_2': 'Harfçik',
      'bot_easy_3': 'Eko',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Tüy Kalem',
      'bot_medium_4': 'Dokumacı',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'Aleph',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Yolcu',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'İlham Perisi',
    },
    'pl': {
      'bot_easy_1': 'Bazgroł',
      'bot_easy_2': 'Literek',
      'bot_easy_3': 'Echo',
      'bot_easy_4': 'Jane',
      'bot_easy_5': 'Twain',
      'bot_medium_1': 'Lexar',
      'bot_medium_2': 'Palabria',
      'bot_medium_3': 'Pióro',
      'bot_medium_4': 'Tkacz',
      'bot_medium_5': 'Narrus',
      'bot_hard_1': 'Poe',
      'bot_hard_2': 'Alef',
      'bot_hard_3': 'Lord Quill',
      'bot_hard_4': 'Versaria',
      'bot_expert_1': 'Pielgrzym',
      'bot_expert_2': 'Goethe',
      'bot_expert_3': 'Muza',
    },
  };
}
