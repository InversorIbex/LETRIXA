// services/custom_league_service.dart
//
// Ligas personalizadas — usuarios PREMIUM crean una liga privada con un
// código de invitación de 6 caracteres. Free + premium pueden unirse.
// La acumulación de puntos en cada liga personalizada y el cierre al
// llegar `ends_at` se gestionan en edge functions de Supabase
// (`create-custom-league`, `join-custom-league`, `close-custom-league`).
// Aquí sólo exponemos el cliente Dart.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'player_registration_service.dart';

class CustomLeague {
  final String code;
  final String creatorId;
  final String name;
  final String language;
  final DateTime startsAt;
  final DateTime endsAt;
  final int maxPlayers;
  final bool isFinished;

  const CustomLeague({
    required this.code,
    required this.creatorId,
    required this.name,
    required this.language,
    required this.startsAt,
    required this.endsAt,
    required this.maxPlayers,
    required this.isFinished,
  });

  factory CustomLeague.fromJson(Map<String, dynamic> j) => CustomLeague(
        code:        j['code'] as String,
        creatorId:   j['creator_id'] as String,
        name:        j['name'] as String,
        language:    j['language'] as String,
        startsAt:    DateTime.parse(j['starts_at'] as String),
        endsAt:      DateTime.parse(j['ends_at'] as String),
        maxPlayers:  (j['max_players'] as num).toInt(),
        isFinished:  j['is_finished'] as bool? ?? false,
      );

  /// Días que faltan para que termine la liga (negativo si ya pasó).
  int get daysRemaining {
    final today = DateTime.now();
    return endsAt.difference(DateTime(today.year, today.month, today.day)).inDays;
  }
}

class CustomLeagueMember {
  final String leagueCode;
  final String playerId;
  final String displayName;
  final int leagueScore;

  const CustomLeagueMember({
    required this.leagueCode,
    required this.playerId,
    required this.displayName,
    required this.leagueScore,
  });

  factory CustomLeagueMember.fromJson(Map<String, dynamic> j) => CustomLeagueMember(
        leagueCode:  j['league_code'] as String,
        playerId:    j['player_id'] as String,
        displayName: (j['display_name'] as String?) ?? '???',
        leagueScore: (j['league_score'] as num?)?.toInt() ?? 0,
      );
}

class CustomLeagueService {
  static final _supabase = Supabase.instance.client;

  /// Crea una liga personalizada (sólo premium). La edge function valida
  /// que el creator tenga `account_type = 'premium'`. Devuelve el código.
  ///
  /// Mandamos también player_id + device_id para soportar el flujo de
  /// promo code (dev) donde el usuario es premium pero no tiene sesión
  /// real de Supabase Auth.
  static Future<String> create({
    required String name,
    required String language,
    required int durationDays,    // 7 / 14 / 30
    int maxPlayers = 20,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final playerId = prefs.getString('player_id') ?? '';
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final response = await _supabase.functions.invoke(
      'create-custom-league',
      body: {
        'name':          name,
        'language':      language,
        'duration_days': durationDays,
        'max_players':   maxPlayers,
        'player_id':     playerId,
        'device_id':     deviceId,
      },
    );

    if (response.status != 200) {
      final err = (response.data as Map?)?['error'] ?? 'create_failed';
      throw Exception(err.toString());
    }

    final data = response.data as Map<String, dynamic>;
    final code = data['code'] as String?;
    if (code == null) throw Exception('respuesta sin code');
    return code;
  }

  /// Unirse a una liga existente con un código.
  /// Para usuarios free / promo dev mandamos player_id en body — el server
  /// lo usa como fallback cuando no hay JWT de Supabase Auth.
  static Future<CustomLeague> join(String code) async {
    final prefs = await SharedPreferences.getInstance();
    final playerId = prefs.getString('player_id') ?? '';

    final response = await _supabase.functions.invoke(
      'join-custom-league',
      body: {
        'code':      code.toUpperCase().trim(),
        'player_id': playerId,
      },
    );

    if (response.status != 200) {
      final err = (response.data as Map?)?['error'] ?? 'join_failed';
      throw Exception(err.toString());
    }

    final data = response.data as Map<String, dynamic>;
    return CustomLeague.fromJson(data['league'] as Map<String, dynamic>);
  }

  /// Lista las ligas personalizadas en las que está el jugador.
  static Future<List<CustomLeague>> listMine(String playerId) async {
    try {
      final rows = await _supabase
          .from('custom_league_members')
          .select('league_code, custom_leagues!inner(*)')
          .eq('player_id', playerId);

      return (rows as List)
          .map((r) => CustomLeague.fromJson(
                r['custom_leagues'] as Map<String, dynamic>,
              ))
          .toList();
    } catch (e) {
      debugPrint('CustomLeagueService.listMine error: $e');
      return [];
    }
  }

  /// Detalle de una liga (sin los miembros).
  static Future<CustomLeague?> get(String code) async {
    try {
      final row = await _supabase
          .from('custom_leagues')
          .select()
          .eq('code', code)
          .maybeSingle();
      if (row == null) return null;
      return CustomLeague.fromJson(row);
    } catch (e) {
      debugPrint('CustomLeagueService.get error: $e');
      return null;
    }
  }

  /// Tabla clasificatoria de una liga.
  static Future<List<CustomLeagueMember>> leaderboard(String code) async {
    try {
      final rows = await _supabase
          .from('custom_league_members')
          .select('league_code, player_id, league_score, public_players!inner(display_name)')
          .eq('league_code', code)
          .order('league_score', ascending: false);

      return (rows as List).map((r) {
        final players = r['public_players'] as Map<String, dynamic>;
        return CustomLeagueMember(
          leagueCode:  r['league_code'] as String,
          playerId:    r['player_id'] as String,
          displayName: players['display_name'] as String? ?? '???',
          leagueScore: (r['league_score'] as num?)?.toInt() ?? 0,
        );
      }).toList();
    } catch (e) {
      debugPrint('CustomLeagueService.leaderboard error: $e');
      return [];
    }
  }

  /// Salir de una liga (DELETE de su fila en custom_league_members).
  /// La policy `delete_self_or_service` permite que el propio jugador la borre.
  static Future<void> leave({
    required String code,
    required String playerId,
  }) async {
    await _supabase
        .from('custom_league_members')
        .delete()
        .eq('league_code', code)
        .eq('player_id', playerId);
  }
}
