// services/consent_service.dart
//
// Consentimiento de privacidad de Google (User Messaging Platform, UMP).
//
// Este es el CMP certificado que Google exige para servir anuncios de AdMob a
// usuarios del EEE (UE) + Reino Unido bajo el RGPD/ePrivacy, y el mensaje de
// regulaciones de EEUU (CCPA/CPRA) a usuarios de EEUU. NO lo sustituye la
// pantalla GDPR propia de la app (GdprService): esa informa sobre nuestro
// tratamiento; ESTA es la que pasa las señales IAB TCF al SDK de anuncios.
//
// Los mensajes se configuran en la consola de AdMob:
//   Privacy & messaging → GDPR  y  Privacy & messaging → US states.
// Google decide por geografía si el formulario debe mostrarse; nosotros solo
// pedimos que se muestre "si es necesario". El SDK de anuncios lee luego el
// consentimiento almacenado (IABTCF_*) por su cuenta, así que las AdRequest
// no necesitan configurarse a mano.
//
// Regla de oro: NUNCA inicializar MobileAds ni cargar anuncios hasta que
// canRequestAds() sea true.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_service.dart';

class ConsentService {
  ConsentService._();

  /// Evita relanzar el flujo más de una vez por sesión.
  static bool _flowStarted = false;

  /// Punto de entrada único: pide/actualiza el estado de consentimiento,
  /// muestra el formulario de Google si hace falta y, solo si se pueden
  /// solicitar anuncios, inicializa el SDK de AdMob y precarga el intersticial.
  ///
  /// Es seguro llamarlo aunque el usuario sea premium: los widgets de banner e
  /// intersticial ya están protegidos por `isPremium`, así que inicializar el
  /// SDK no muestra nada por sí mismo.
  static Future<void> gatherConsentAndInitAds() async {
    if (_flowStarted) return;
    _flowStarted = true;

    final params = ConsentRequestParameters();

    final completer = Completer<void>();

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        // Estado disponible. Mostrar el formulario solo si Google lo requiere
        // (usuarios del EEE/UK sin decisión previa, o EEUU según el mensaje).
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
          if (error != null) {
            debugPrint(
              'ConsentService: error al mostrar el formulario: '
              '${error.errorCode} ${error.message}',
            );
          }
          // Con o sin formulario mostrado, ya podemos decidir sobre anuncios.
          _maybeInitAds();
          if (!completer.isCompleted) completer.complete();
        });
      },
      (FormError error) {
        // Fallo al actualizar el estado (p. ej. sin red). Intentamos igualmente
        // inicializar anuncios: si no hay consentimiento válido almacenado, el
        // SDK sirve no personalizados o nada, nunca personalizados sin base.
        debugPrint(
          'ConsentService: fallo requestConsentInfoUpdate: '
          '${error.errorCode} ${error.message}',
        );
        _maybeInitAds();
        if (!completer.isCompleted) completer.complete();
      },
    );

    return completer.future;
  }

  /// Inicializa AdMob y precarga el intersticial SOLO si el consentimiento
  /// permite solicitar anuncios. Idempotente.
  static Future<void> _maybeInitAds() async {
    final canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (!canRequestAds) {
      debugPrint(
        'ConsentService: canRequestAds=false → no se inicializa AdMob.',
      );
      return;
    }
    await AdService.initialize();
    // Precargar el primer intersticial en background (no bloquea).
    unawaited(AdService.loadInterstitialAd());
  }

  /// ¿Debe ofrecerse al usuario un botón para gestionar su consentimiento?
  /// Cuando es true (típicamente en el EEE/UK), añade en Ajustes una opción
  /// que llame a [showPrivacyOptions]. Requerido por el RGPD: el usuario debe
  /// poder cambiar o retirar su decisión.
  static Future<bool> isPrivacyOptionsRequired() async {
    final status =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  /// Reabre el formulario de consentimiento para que el usuario cambie su
  /// decisión. Llamar desde el botón "Gestionar consentimiento" de Ajustes.
  static Future<void> showPrivacyOptions() async {
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (error != null) {
        debugPrint(
          'ConsentService: error showPrivacyOptionsForm: '
          '${error.errorCode} ${error.message}',
        );
      }
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }
}
