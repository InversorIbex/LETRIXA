// services/deep_link_service.dart
// Manejo de deep links / App Links del Modo Duelo.
//
// Captura el enlace inicial (arranque en frío) y el stream (app ya abierta).
// Si la URI coincide con `/duel/<id>` navega a PlayDuelScreen.
//
// Escrito de forma agnóstica de plataforma: cuando se añada iOS bastará con
// publicar el apple-app-site-association — esta lógica no cambia.
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';

class DeepLinkService {
  DeepLinkService._();

  /// Key del Navigator raíz — permite navegar desde fuera del árbol de
  /// widgets cuando llega un enlace con la app ya abierta.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _sub;

  /// Enlace de duelo pendiente de resolver (llegó antes de que la navegación
  /// principal estuviera lista, p.ej. durante el splash).
  static String? pendingDuelId;

  /// `true` cuando la app ya está en una pantalla estable (home).
  static bool _ready = false;

  /// Inicializa la captura de enlaces. Llamar una vez al arrancar la app.
  static Future<void> init() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        final id = _duelIdFrom(initial);
        if (id != null) pendingDuelId = id;
      }
    } catch (e) {
      debugPrint('DeepLinkService.init getInitialLink error: $e');
    }

    _sub = _appLinks.uriLinkStream.listen((uri) {
      final id = _duelIdFrom(uri);
      if (id == null) return;
      if (_ready) {
        navigatorKey.currentState
            ?.pushNamed('/duel-play', arguments: id);
      } else {
        // Llegó durante el arranque: se encola y se resuelve en markReady().
        pendingDuelId = id;
      }
    }, onError: (Object e) {
      debugPrint('DeepLinkService uriLinkStream error: $e');
    });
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

  /// Marca que la navegación principal está lista (llamar tras llegar a home)
  /// y resuelve cualquier enlace de duelo encolado.
  static void markReady() {
    _ready = true;
    flushPending();
  }

  /// Resuelve el enlace de duelo pendiente, si lo hay.
  static void flushPending() {
    final id = pendingDuelId;
    if (id == null) return;
    pendingDuelId = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.pushNamed('/duel-play', arguments: id);
    });
  }

  static void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
