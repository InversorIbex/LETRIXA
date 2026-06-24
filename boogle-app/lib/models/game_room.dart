// models/game_room.dart - VERSIÓN COMPLETA CORREGIDA
import 'package:flutter/material.dart';

enum RoomStatus { waiting, playing, finished }

enum GameLanguage {
  es,      // Español
  enUS,    // English (US)
  enGB,    // English (UK)
  fr,      // Français
  de,      // Deutsch
  it,      // Italiano
  ptBR,    // Português (Brasil)
  ptPT,    // Português (Portugal)
  nl,      // Nederlands
  id,      // Bahasa Indonesia
  tr,      // Türkçe
  pl;      // Polski

  // Nombre para mostrar en UI
  String get displayName {
    switch (this) {
      case GameLanguage.es:
        return 'Español';
      case GameLanguage.enUS:
        return 'English (US)';
      case GameLanguage.enGB:
        return 'English (UK)';
      case GameLanguage.fr:
        return 'Français';
      case GameLanguage.de:
        return 'Deutsch';
      case GameLanguage.it:
        return 'Italiano';
      case GameLanguage.ptBR:
        return 'Português (BR)';
      case GameLanguage.ptPT:
        return 'Português (PT)';
      case GameLanguage.nl:
        return 'Nederlands';
      case GameLanguage.id:
        return 'Bahasa Indonesia';
      case GameLanguage.tr:
        return 'Türkçe';
      case GameLanguage.pl:
        return 'Polski';
    }
  }
  
  // Emoji de bandera
  String get flag {
    switch (this) {
      case GameLanguage.es:
        return '🇪🇸';
      case GameLanguage.enUS:
        return '🇺🇸';
      case GameLanguage.enGB:
        return '🇬🇧';
      case GameLanguage.fr:
        return '🇫🇷';
      case GameLanguage.de:
        return '🇩🇪';
      case GameLanguage.it:
        return '🇮🇹';
      case GameLanguage.ptBR:
        return '🇧🇷';
      case GameLanguage.ptPT:
        return '🇵🇹';
      case GameLanguage.nl:
        return '🇳🇱';
      case GameLanguage.id:
        return '🇮🇩';
      case GameLanguage.tr:
        return '🇹🇷';
      case GameLanguage.pl:
        return '🇵🇱';
    }
  }

  // Idiomas hablados en varias regiones (mismo idioma, distinta bandera/variante).
  // Sirve para mostrar un distintivo "varias regiones" en el selector.
  bool get isMultiRegion =>
      this == GameLanguage.es ||
      this == GameLanguage.enUS ||
      this == GameLanguage.enGB ||
      this == GameLanguage.ptBR ||
      this == GameLanguage.ptPT;

  // Código de locale para Flutter
  String get localeCode {
    switch (this) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
        return 'en_US';
      case GameLanguage.enGB:
        return 'en_GB';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.it:
        return 'it';
      case GameLanguage.ptBR:
        return 'pt_BR';
      case GameLanguage.ptPT:
        return 'pt_PT';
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

  // Para diccionario de palabras del juego
  String get dictionaryName {
    switch (this) {
      case GameLanguage.es:
        return 'spanish';
      case GameLanguage.enUS:
      case GameLanguage.enGB:
        return 'english';
      case GameLanguage.fr:
        return 'french';
      case GameLanguage.de:
        return 'deutsch';
      case GameLanguage.it:
        return 'italian';
      case GameLanguage.ptBR:
      case GameLanguage.ptPT:
        return 'portuguese';
      case GameLanguage.nl:
        return 'dutch';
      case GameLanguage.id:
        return 'indonesian';
      case GameLanguage.tr:
        return 'turkish';
      case GameLanguage.pl:
        return 'polish';
    }
  }
  
  // Convertir desde Locale
  static GameLanguage fromLocale(Locale locale) {
    final languageCode = locale.languageCode.toLowerCase();
    final countryCode = locale.countryCode?.toUpperCase();
    
    switch (languageCode) {
      case 'es':
        return GameLanguage.es;
      case 'en':
        if (countryCode == 'US') {
          return GameLanguage.enUS;
        }
        return GameLanguage.enGB; // Default inglés británico
      case 'fr':
        return GameLanguage.fr;
      case 'de':
        return GameLanguage.de;
      case 'it':
        return GameLanguage.it;
      case 'pt':
        if (countryCode == 'BR') {
          return GameLanguage.ptBR;
        }
        return GameLanguage.ptPT;
      case 'nl':
        return GameLanguage.nl;
      case 'id':
        return GameLanguage.id;
      case 'tr':
        return GameLanguage.tr;
      case 'pl':
        return GameLanguage.pl;
      default:
        return GameLanguage.enGB; // Fallback a inglés británico
    }
  }
  
  // Convertir a Locale
  Locale toLocale() {
    switch (this) {
      case GameLanguage.es:
        return const Locale('es');
      case GameLanguage.enUS:
        return const Locale('en', 'US');
      case GameLanguage.enGB:
        return const Locale('en', 'GB');
      case GameLanguage.fr:
        return const Locale('fr');
      case GameLanguage.de:
        return const Locale('de');
      case GameLanguage.it:
        return const Locale('it');
      case GameLanguage.ptBR:
        return const Locale('pt', 'BR');
      case GameLanguage.ptPT:
        return const Locale('pt', 'PT');
      case GameLanguage.nl:
        return const Locale('nl');
      case GameLanguage.id:
        return const Locale('id');
      case GameLanguage.tr:
        return const Locale('tr');
      case GameLanguage.pl:
        return const Locale('pl');
    }
  }
}

class GameRoom {
  final String code;
  final String hostId;
  final int boardSize;
  final GameLanguage language;
  final RoomStatus status;
  final DateTime? createdAt;
  // Capacidad máxima de la sala: 4 si el host es free, 10 si premium
  // (configurado al crear la sala vía createRoom).
  final int maxPlayers;
  // Rondas que durará la partida (1-5). Por defecto 5 — coincide con la
  // constante histórica GameConfig.maxRounds para preservar el comportamiento
  // de salas creadas antes de la migración 019.
  final int totalRounds;

  GameRoom({
    required this.code,
    required this.hostId,
    required this.boardSize,
    required this.language,
    required this.status,
    this.createdAt,
    this.maxPlayers = 4,
    this.totalRounds = 5,
  });

  factory GameRoom.fromJson(Map<String, dynamic> json) {
    return GameRoom(
      code: json['code'] as String,
      hostId: json['host_id'] as String,
      boardSize: json['board_size'] as int,
      language: _languageFromString(json['language'] as String? ?? 'en_GB'),
      status: _statusFromString(json['status'] as String),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 4,
      totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'host_id': hostId,
      'board_size': boardSize,
      'language': _languageToString(language),
      'status': _statusToString(status),
      'created_at': createdAt?.toIso8601String(),
      'max_players': maxPlayers,
      'total_rounds': totalRounds,
    };
  }

  // 🔧 CORREGIDO - Maneja todos los idiomas
  static GameLanguage _languageFromString(String language) {
    switch (language) {
      case 'es':
        return GameLanguage.es;
      case 'en_US':
        return GameLanguage.enUS;
      case 'en_GB':
      case 'en': // Retrocompatibilidad
        return GameLanguage.enGB;
      case 'fr':
        return GameLanguage.fr;
      case 'de':
        return GameLanguage.de;
      case 'it':
        return GameLanguage.it;
      case 'pt_BR':
        return GameLanguage.ptBR;
      case 'pt_PT':
      case 'pt': // Retrocompatibilidad
        return GameLanguage.ptPT;
      case 'nl':
        return GameLanguage.nl;
      case 'id':
        return GameLanguage.id;
      case 'tr':
        return GameLanguage.tr;
      case 'pl':
        return GameLanguage.pl;
      default:
        return GameLanguage.enGB; // Fallback a inglés británico
    }
  }

  // 🔧 CORREGIDO - Convierte todos los idiomas
  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
        return 'en_US';
      case GameLanguage.enGB:
        return 'en_GB';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.it:
        return 'it';
      case GameLanguage.ptBR:
        return 'pt_BR';
      case GameLanguage.ptPT:
        return 'pt_PT';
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

  static RoomStatus _statusFromString(String status) {
    switch (status) {
      case 'waiting':
        return RoomStatus.waiting;
      case 'playing':
        return RoomStatus.playing;
      case 'finished':
        return RoomStatus.finished;
      default:
        return RoomStatus.waiting;
    }
  }

  static String _statusToString(RoomStatus status) {
    switch (status) {
      case RoomStatus.waiting:
        return 'waiting';
      case RoomStatus.playing:
        return 'playing';
      case RoomStatus.finished:
        return 'finished';
    }
  }
}