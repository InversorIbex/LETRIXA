// services/deep_link_service.dart
// Manejo de deep links / App Links de la app.
//
// Captura el enlace inicial (arranque en frío) y el stream (app ya abierta).
// - `/duel/<id>`    → navega a PlayDuelScreen.
// - `/join/<código>` → navega a JoinRoomScreen con el código prerrellenado.
//
// Escrito de forma agnóstica de plataforma: cuando se añada iOS bastará con
// publicar el apple-app-site-association — esta lógica no cambia.
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_localizations.dart';
import 'friend_service.dart';

class DeepLinkService {
  DeepLinkService._();

  /// Key del Navigator raíz — permite navegar desde fuera del árbol de
  /// widgets cuando llega un enlace con la app ya abierta.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _sub;

  /// Canal nativo que devuelve el URI capturado por MainActivity.kt antes de
  /// que Flutter arranque (ver init()).
  static const MethodChannel _nativeChannel =
      MethodChannel('com.letrixa.app/deeplink');

  /// Enlace de duelo pendiente de resolver (llegó antes de que la navegación
  /// principal estuviera lista, p.ej. durante el splash).
  static String? pendingDuelId;

  /// Código de sala pendiente (enlace /join/<código> llegado antes de que la
  /// navegación principal estuviera lista).
  static String? pendingJoinCode;

  /// Código de invitación de AMISTAD pendiente (enlace /friend/<código>).
  static String? pendingFriendCode;

  /// `true` cuando la app ya está en una pantalla estable (home).
  static bool _ready = false;

  /// Inicializa la captura de enlaces. Llamar una vez al arrancar la app.
  ///
  /// Orden:
  /// 1. Pedir al canal nativo si hay un URI capturado en `MainActivity.kt`.
  ///    En cold start con intent VIEW, `app_links` + `supabase_flutter` se
  ///    pisan al procesar el initial intent y cuelgan el arranque. Por eso
  ///    MainActivity intercepta y vacía el intent ANTES de inicializar
  ///    FlutterEngine, y aquí lo recogemos vía MethodChannel.
  /// 2. Registrar el stream de app_links para warm start (app ya abierta).
  /// 3. Si el nativo NO trajo URI, consultar `getInitialLink()` con timeout
  ///    (cubre arranques donde la app llega por algún otro mecanismo).
  static Future<void> init() async {
    // 1) Workaround nativo: cold start con VIEW intent del App Link de duelo.
    try {
      final nativeUrl = await _nativeChannel
          .invokeMethod<String>('consumePendingDuelUrl')
          .timeout(const Duration(seconds: 1), onTimeout: () => null);
      if (nativeUrl != null && nativeUrl.isNotEmpty) {
        final uri = Uri.parse(nativeUrl);
        final id = _duelIdFrom(uri);
        final code = _joinCodeFrom(uri);
        final friend = _friendCodeFrom(uri);
        if (id != null) {
          pendingDuelId = id;
          debugPrint('DeepLinkService: native deep link captured, id=$id');
        } else if (friend != null) {
          pendingFriendCode = friend;
          debugPrint('DeepLinkService: native friend link captured');
        } else if (code != null) {
          pendingJoinCode = code;
          debugPrint('DeepLinkService: native join link captured, code=$code');
        }
      }
    } catch (e) {
      debugPrint('DeepLinkService: native channel error: $e');
    }

    // 2) Stream para warm start (app en background recibe el intent VIEW).
    _sub = _appLinks.uriLinkStream.listen((uri) {
      final id = _duelIdFrom(uri);
      if (id != null) {
        if (_ready) {
          navigatorKey.currentState?.pushNamed('/duel-play', arguments: id);
        } else {
          pendingDuelId = id;
        }
        return;
      }
      final friend = _friendCodeFrom(uri);
      if (friend != null) {
        if (_ready) {
          _askToAcceptFriend(friend);
        } else {
          pendingFriendCode = friend;
        }
        return;
      }
      final code = _joinCodeFrom(uri);
      if (code != null) {
        if (_ready) {
          navigatorKey.currentState?.pushNamed('/join', arguments: code);
        } else {
          pendingJoinCode = code;
        }
      }
    }, onError: (Object e) {
      debugPrint('DeepLinkService: uriLinkStream error: $e');
    });

    // 3) Sólo consultar getInitialLink si el canal nativo no capturó el URI.
    if (pendingDuelId == null &&
        pendingJoinCode == null &&
        pendingFriendCode == null) {
      try {
        final initial = await _appLinks
            .getInitialLink()
            .timeout(const Duration(seconds: 2), onTimeout: () => null);
        if (initial != null) {
          final id = _duelIdFrom(initial);
          if (id != null) {
            pendingDuelId = id;
          } else {
            pendingFriendCode = _friendCodeFrom(initial);
            if (pendingFriendCode == null) {
              pendingJoinCode = _joinCodeFrom(initial);
            }
          }
        }
      } catch (e) {
        debugPrint('DeepLinkService: getInitialLink error: $e');
      }
    }
  }

  /// Extrae el id de un enlace de duelo `.../duel/<id>`. Devuelve null si la
  /// URI no es un enlace de duelo.
  static String? _duelIdFrom(Uri uri) {
    final segments = uri.pathSegments;
    final idx = segments.indexOf('duel');
    if (idx >= 0 && idx + 1 < segments.length) {
      final id = segments[idx + 1];
      return id.isNotEmpty ? id : null;
    }
    return null;
  }

  /// Extrae el código de sala de un enlace `.../join/<código>` (6 caracteres
  /// alfanuméricos). Devuelve null si la URI no es un enlace de unirse.
  static String? _joinCodeFrom(Uri uri) {
    final segments = uri.pathSegments;
    final idx = segments.indexOf('join');
    if (idx >= 0 && idx + 1 < segments.length) {
      final code = segments[idx + 1].toUpperCase();
      return RegExp(r'^[A-Z0-9]{6}$').hasMatch(code) ? code : null;
    }
    return null;
  }

  /// Extrae el código de un enlace de amistad `.../friend/<código>`.
  static String? _friendCodeFrom(Uri uri) {
    final segments = uri.pathSegments;
    final idx = segments.indexOf('friend');
    if (idx >= 0 && idx + 1 < segments.length) {
      final code = segments[idx + 1].toUpperCase();
      return RegExp(r'^[A-Z0-9]{8}$').hasMatch(code) ? code : null;
    }
    return null;
  }

  /// Marca que la navegación principal está lista (llamar tras llegar a home)
  /// y resuelve cualquier enlace de duelo encolado.
  static void markReady() {
    _ready = true;
    flushPending();
  }

  /// Resuelve el enlace pendiente (duelo, amistad o unirse a sala), si lo hay.
  static void flushPending() {
    final friend = pendingFriendCode;
    if (friend != null) {
      pendingFriendCode = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _askToAcceptFriend(friend);
      });
      return;
    }
    final id = pendingDuelId;
    if (id != null) {
      pendingDuelId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed('/duel-play', arguments: id);
      });
      return;
    }
    final code = pendingJoinCode;
    if (code != null) {
      pendingJoinCode = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.pushNamed('/join', arguments: code);
      });
    }
  }

  /// Enlace de amistad: NUNCA se acepta solo. Quien abre el enlace ve qué está
  /// a punto de hacer y decide; solo entonces se crea la amistad, y a partir de
  /// ahí los dos se ven en la lista del otro (la amistad es una única fila
  /// simétrica en la BD, ver migración 037).
  static Future<void> _askToAcceptFriend(String code) async {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final l10n = AppLocalizations.of(context);

    final accept = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Text('🤝', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.translate('friendsInviteTitle'))),
          ],
        ),
        content: Text(l10n.translate('friendsInviteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('decline')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.translate('friendsInviteAccept')),
          ),
        ],
      ),
    );
    if (accept != true) return;

    // El messenger se resuelve del contexto VIVO tras cerrarse el diálogo (el
    // de antes puede haber muerto con él).
    final current = navigatorKey.currentContext;
    if (current == null) return;
    final messenger = ScaffoldMessenger.maybeOf(current);
    try {
      final name = await FriendService.acceptInvite(code);
      messenger?.showSnackBar(SnackBar(
        content: Text(
          l10n.translate('friendsAdded').replaceAll('{name}', name),
        ),
      ));
      navigatorKey.currentState?.pushNamed('/friends');
    } on FriendInviteError catch (e) {
      messenger?.showSnackBar(SnackBar(
        content: Text(l10n.translate(
          e.reason == 'invite_self'
              ? 'friendsInviteSelf'
              : 'friendsInviteExpired',
        )),
      ));
    } catch (e) {
      debugPrint('DeepLinkService: accept friend error: $e');
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.translate('friendsError'))),
      );
    }
  }

  static void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
