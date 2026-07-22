// services/analytics_consent_service.dart
//
// Aplica el consentimiento de analítica no esencial a Firebase. Por RGPD/KVKK/
// UU-PDP, Analytics y Crashlytics deben permanecer DESACTIVADOS hasta que el
// usuario acepte explícitamente (interruptor "analítica" de la pantalla de
// consentimiento). En el primer arranque, antes de consentir, quedan apagados.
//
// Llamar:
//   • En main(), tras Firebase.initializeApp → apply() (respeta el estado
//     guardado; en primera ejecución → desactivado).
//   • Al aceptar el consentimiento (diálogo/pantalla) → apply() de nuevo para
//     activarlo en caliente si el usuario marcó la analítica.

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'gdpr_service.dart';

class AnalyticsConsentService {
  static Future<void> apply() async {
    final analytics = await GdprService.getAnalyticsConsent();

    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(analytics);

    // Crashlytics: sólo en builds de release Y con consentimiento. En debug
    // nunca se envían crashes (solo interesan los reales).
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(kReleaseMode && analytics);
  }
}
