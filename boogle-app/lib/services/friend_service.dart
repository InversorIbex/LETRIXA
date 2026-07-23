// services/friend_service.dart — Cliente de la Edge Function `friends`.
//
// Se añade a un amigo SOLO por enlace (no hay buscador de usuarios): tú decides
// a quién mandas tu enlace, y quien lo abre ve de quién viene antes de aceptar.
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'player_registration_service.dart';

class Friend {
  final String id;
  final String displayName;
  final String avatar;
  final int elo;
  final int league;
  final String? language;
  final DateTime? lastPlayedAt;

  const Friend({
    required this.id,
    required this.displayName,
    required this.avatar,
    required this.elo,
    required this.league,
    this.language,
    this.lastPlayedAt,
  });

  /// "En línea" a partir del latido de presencia (update-player-activity, que el
  /// cliente refresca al abrir/usar la app). 5 minutos es el margen en el que
  /// decir "está jugando ahora" sigue siendo cierto.
  bool get isOnline {
    final t = lastPlayedAt;
    if (t == null) return false;
    return DateTime.now().difference(t) < const Duration(minutes: 5);
  }

  /// Ruta de asset lista para AvatarWidget. El backend puede guardar la ruta
  /// completa ('assets/images/avatars/Avatar_1.webp') o la forma corta
  /// 'Avatar_1' (matchmaking / DEFAULT de la columna): normalizamos ambas.
  String get avatarPath {
    final a = avatar;
    if (a.startsWith('assets/') || a.startsWith('http')) return a;
    if (RegExp(r'^Avatar_\d+$').hasMatch(a)) {
      return 'assets/images/avatars/$a.webp';
    }
    // Cualquier otra cosa (vacío, emoji antiguo): avatar por defecto.
    return 'assets/images/avatars/Avatar_1.webp';
  }

  factory Friend.fromJson(Map<String, dynamic> j) => Friend(
        id: j['friend_id'] as String,
        displayName: (j['display_name'] as String?) ?? '—',
        avatar: (j['avatar'] as String?) ?? 'Avatar_1',
        elo: (j['elo'] as num?)?.toInt() ?? 1000,
        league: (j['league'] as num?)?.toInt() ?? 1,
        language: j['language'] as String?,
        lastPlayedAt: j['last_played_at'] == null
            ? null
            : DateTime.tryParse(j['last_played_at'] as String)?.toLocal(),
      );
}

/// Invitación a jugar una sala en tiempo real, recibida de un amigo.
class GameInvite {
  final String id;
  final String fromName;
  final String roomCode;

  const GameInvite({
    required this.id,
    required this.fromName,
    required this.roomCode,
  });

  factory GameInvite.fromJson(Map<String, dynamic> j) => GameInvite(
        id: j['id'] as String,
        fromName: (j['display_name'] as String?) ?? '—',
        roomCode: j['room_code'] as String,
      );
}

/// El enlace no se pudo aceptar. `reason` distingue los casos que el usuario
/// puede entender (caducado, tu propio enlace) del resto.
class FriendInviteError implements Exception {
  final String reason; // 'invite_not_found' | 'invite_self' | 'error'
  const FriendInviteError(this.reason);
}

class FriendService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<String?> _playerId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('player_id');
    return (id != null && id.isNotEmpty) ? id : null;
  }

  static Future<Map<String, dynamic>> _invoke(
    String action, [
    Map<String, dynamic> extra = const {},
  ]) async {
    final playerId = await _playerId();
    if (playerId == null) throw Exception('no_player');
    final deviceId = await PlayerRegistrationService.getDeviceId();

    final res = await _client.functions.invoke('friends', body: {
      'action': action,
      'playerId': playerId,
      'deviceId': deviceId,
      ...extra,
    });

    final data = res.data;
    if (data is! Map) throw Exception('friends/$action: HTTP ${res.status}');
    final map = Map<String, dynamic>.from(data);

    if (map['error'] is String) {
      final err = map['error'] as String;
      if (err == 'invite_not_found' || err == 'invite_self') {
        throw FriendInviteError(err);
      }
      throw Exception('friends/$action: $err');
    }
    return map;
  }

  /// Enlace de invitación propio (estable: siempre el mismo hasta que caduca).
  static Future<String> inviteLink() async {
    final map = await _invoke('inviteLink');
    return map['url'] as String;
  }

  /// Acepta el enlace de otro. Devuelve el nombre del nuevo amigo.
  static Future<String> acceptInvite(String code) async {
    final map = await _invoke('accept', {'code': code});
    final friend = map['friend'];
    if (friend is Map && friend['display_name'] is String) {
      return friend['display_name'] as String;
    }
    return '—';
  }

  /// Amigos, ya ordenados por ELO (la lista y el ranking son lo mismo).
  static Future<List<Friend>> list() async {
    final map = await _invoke('list');
    final raw = (map['friends'] as List?) ?? const [];
    return raw
        .map((e) => Friend.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> remove(String friendId) async {
    await _invoke('remove', {'friendId': friendId});
  }

  /// Invita a un amigo a una sala ya creada.
  static Future<void> inviteToGame({
    required String friendId,
    required String roomCode,
  }) async {
    await _invoke('inviteToGame', {
      'friendId': friendId,
      'roomCode': roomCode,
    });
  }

  /// Invitaciones a partida pendientes. Se sondea (no hay push todavía), así
  /// que los fallos son silenciosos: no vale la pena molestar por un sondeo.
  static Future<List<GameInvite>> pendingGameInvites() async {
    try {
      final map = await _invoke('gameInvites');
      final raw = (map['invites'] as List?) ?? const [];
      return raw
          .map((e) => GameInvite.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      debugPrint('FriendService.pendingGameInvites: $e');
      return const [];
    }
  }

  /// Responde a una invitación. Devuelve el código de sala si se acepta.
  static Future<String?> answerGameInvite({
    required String inviteId,
    required bool accept,
  }) async {
    final map = await _invoke('answerInvite', {
      'inviteId': inviteId,
      'accept': accept,
    });
    return map['roomCode'] as String?;
  }
}
