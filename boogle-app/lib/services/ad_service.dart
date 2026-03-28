// services/ad_service.dart
// Gestión de anuncios AdMob para usuarios FREE de LETRIXA.
// Los usuarios PREMIUM nunca ven anuncios.
// IDs de TEST de Google — reemplazar por IDs reales antes de publicar en Play Store.

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static bool _initialized = false;

  // IDs de TEST de Google (válidos para desarrollo)
  static const String _bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  static InterstitialAd? _interstitialAd;
  static bool _isInterstitialReady = false;

  // ============================================================================
  // INICIALIZACIÓN (llamar en main.dart antes de runApp)
  // ============================================================================

  static Future<void> initialize() async {
    if (_initialized) return;
    await MobileAds.instance.initialize();
    _initialized = true;
    debugPrint('✅ AdService: MobileAds inicializado');
  }

  // ============================================================================
  // BANNER
  // ============================================================================

  /// Carga un banner. Llamar en initState() de la pantalla correspondiente.
  /// Devuelve null si falla la carga.
  static Future<BannerAd?> loadBannerAd({
    required VoidCallback onLoaded,
  }) async {
    final banner = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('AdService: banner fallido: $error');
        },
      ),
    );
    await banner.load();
    return banner;
  }

  // ============================================================================
  // INTERSTICIAL
  // ============================================================================

  /// Carga el intersticial en background (precargar con anticipación).
  static Future<void> loadInterstitialAd() async {
    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialReady = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialReady = false;
              _interstitialAd = null;
              loadInterstitialAd(); // precargar el siguiente
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _isInterstitialReady = false;
              _interstitialAd = null;
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('AdService: intersticial fallido: $error');
          _isInterstitialReady = false;
        },
      ),
    );
  }

  /// Muestra el intersticial si está listo. Nunca bloquea si no lo está.
  /// Solo llamar entre partidas, NUNCA durante el juego.
  static Future<void> showInterstitialAd() async {
    if (_isInterstitialReady && _interstitialAd != null) {
      await _interstitialAd!.show();
    }
  }

  // ============================================================================
  // DISPOSE
  // ============================================================================

  static void disposeAll() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isInterstitialReady = false;
  }
}
