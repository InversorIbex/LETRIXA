// services/reaction_service.dart — Transporte de las reacciones entre rivales.
//
// Va por BROADCAST de Realtime, no por tabla: una reacción es efímera (se ve y
// se olvida) y persistirla solo añadiría escrituras y limpieza a la BD. El
// precio es que quien no esté en el canal en ese instante se la pierde, que es
// exactamente el comportamiento que queremos.
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../utils/reactions.dart';

class ReactionService {
  ReactionService({required this.roomCode, required this.playerId});

  final String roomCode;
  final String playerId;

  RealtimeChannel? _channel;

  static const String _event = 'reaction';

  /// Abre el canal de la sala. [onReaction] solo recibe las del RIVAL: las
  /// propias ya las pinta el emisor sin esperar al servidor.
  void connect(void Function(ReactionKind) onReaction) {
    if (_channel != null) return;

    _channel = Supabase.instance.client
        .channel('reactions:$roomCode')
        .onBroadcast(
          event: _event,
          callback: (payload) {
            final from = payload['playerId'] as String?;
            if (from == null || from == playerId) return;

            final kind = ReactionKind.fromEmoji(payload['emoji'] as String? ?? '');
            if (kind != null) onReaction(kind);
          },
        )
        .subscribe();
  }

  /// Envía una reacción. Best-effort: si el canal aún no está listo o falla el
  /// envío, la partida sigue — no vale la pena molestar al usuario por un emoji.
  Future<void> send(ReactionKind kind) async {
    final channel = _channel;
    if (channel == null) return;
    try {
      await channel.sendBroadcastMessage(
        event: _event,
        payload: {'playerId': playerId, 'emoji': kind.emoji},
      );
    } catch (e) {
      debugPrint('ReactionService.send: $e');
    }
  }

  void dispose() {
    _channel?.unsubscribe();
    _channel = null;
  }
}
