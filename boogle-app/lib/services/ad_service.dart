// services/ad_service.dart
// Gestión de anuncios AdMob para usuarios FREE de LETRIXA.
// Los usuarios PREMIUM nunca ven anuncios.
// Los IDs vienen de AppConfig: por defecto usa los IDs de TEST de Google;
// pasa los reales con --dart-define=ADMOB_BANNER_ID y ADMOB_INTERSTITIAL_ID.

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_config.dart';

class AdService {
  static bool _initialized = false;

  static String get _bannerAdUnitId => AppConfig.admobBannerId;
  static String get _interstitialAdUnitId => AppConfig.admobInterstitialId;

  static InterstitialAd? _interstitialAd;
  static bool _isInterstitialReady = false;

  // ============================================================================
  // INICIALIZACIÓN (llamar en main.dart antes de runApp)
  // ============================================================================

  static Future<void> initialize() async {
    if (_initialized) return;
    await MobileAds.instance.initialize();
    _initialized = true;
    if (AppConfig.usingTestAds) {
      debugPrint('✅ AdService: MobileAds inicializado (TEST IDs)');
    } else {
      debugPrint('✅ AdService: MobileAds inicializado (PROD IDs)');
    }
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

  /// Incrementa un contador persistente identificado por [counterKey] y, cada
  /// [everyN] partidas, muestra un intersticial. Pensado para llamarse SOLO
  /// con usuarios FREE y entre partidas (nunca durante el juego).
  ///
  /// Ejemplos de uso:
  ///  - Individual: counterKey 'ad_solo_game_count', everyN 10
  ///  - Duelo:      counterKey 'ad_duel_game_count', everyN 3
  static Future<void> maybeShowInterstitialEveryN({
    required String counterKey,
    required int everyN,
  }) async {
    if (everyN <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(counterKey) ?? 0) + 1;
    await prefs.setInt(counterKey, count);
    if (count % everyN == 0) {
      await showInterstitialAd();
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
