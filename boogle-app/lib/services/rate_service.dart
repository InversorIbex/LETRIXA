// services/rate_service.dart — Valorar la app en Google Play.
//
// Google limita el diálogo nativo (In-App Review) con una cuota opaca: puede no
// aparecer aunque `isAvailable()` diga que sí (usuario ya valoró, demasiadas
// peticiones recientes, build sin firmar…). Y la API NO informa de si se mostró.
// Por eso el botón de Ajustes es explícito: si el diálogo no aparece, el usuario
// se queda sin feedback. Se abre la ficha de Play como red de seguridad cuando
// el diálogo nativo no está disponible.
import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/constants.dart';

class RateService {
  static final InAppReview _inAppReview = InAppReview.instance;

  /// Pide la valoración. Devuelve `true` si se lanzó el diálogo nativo y `false`
  /// si hubo que caer a la ficha de Play Store (o si todo falló).
  static Future<bool> requestReview() async {
    try {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        return true;
      }
    } catch (e) {
      debugPrint('RateService.requestReview: $e');
    }
    await openStoreListing();
    return false;
  }

  /// Abre la ficha de la app en Play Store (app nativa si está, si no navegador).
  static Future<void> openStoreListing() async {
    try {
      await launchUrl(
        Uri.parse(AppUrls.playStore),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('RateService.openStoreListing: $e');
    }
  }
}
