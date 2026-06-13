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
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return 'pt';
    }
  }

  /// Nombre del bot en el idioma dado (cae a inglés y, en último término, al id).
  static String of(String botId, GameLanguage language) {
    final m = _names[_base(language)] ?? _names['en']!;
    return m[botId] ?? _names['en']![botId] ?? botId;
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
  };
}
