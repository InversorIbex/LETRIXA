// services/ad_service.dart
// Gestión de anuncios AdMob para usuarios FREE de LETRIXA.
// Los usuarios PREMIUM nunca ven anuncios.
// Los IDs vienen de AppConfig: por defecto usa los IDs de TEST de Google;
// pasa los reales con --dart-define=ADMOB_BANNER_ID y ADMOB_INTERSTITIAL_ID.

import 'dart:async';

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
  ///
  /// [size] permite pasar un tamaño adaptativo al ancho real de la pantalla.
  /// Si no se pasa, cae al banner clásico de 320×50 — que en una tablet se ve
  /// como un sello en mitad de una barra vacía.
  static Future<BannerAd?> loadBannerAd({
    required VoidCallback onLoaded,
    AdSize? size,
  }) async {
    final banner = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: size ?? AdSize.banner,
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
          // Reintento con espera creciente. Sin esto, un único fallo de carga
          // (arrancar sin cobertura, sin inventario en ese momento) dejaba
          // `_isInterstitialReady` en false para SIEMPRE: nadie volvía a
          // pedirlo y el jugador no veía un intersticial en toda la sesión.
          _scheduleInterstitialRetry();
        },
      ),
    );
  }

  /// Reintentos de carga del intersticial: 30 s, 60 s, 120 s… hasta 5 minutos.
  static int _interstitialRetries = 0;
  static Timer? _interstitialRetryTimer;

  static void _scheduleInterstitialRetry() {
    _interstitialRetryTimer?.cancel();
    final seconds = (30 << _interstitialRetries).clamp(30, 300);
    _interstitialRetries++;
    _interstitialRetryTimer = Timer(Duration(seconds: seconds), () {
      if (!_isInterstitialReady) loadInterstitialAd();
    });
  }

  /// Muestra el intersticial si está listo. Nunca bloquea si no lo está.
  /// Solo llamar entre partidas, NUNCA durante el juego.
  /// Devuelve true solo si se llegó a mostrar.
  static Future<bool> showInterstitialAd() async {
    if (!_isInterstitialReady || _interstitialAd == null) {
      // Aprovechamos para dejarlo cargando de cara a la próxima.
      unawaited(loadInterstitialAd());
      return false;
    }
    await _interstitialAd!.show();
    _interstitialRetries = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastInterstitialMs, DateTime.now().millisecondsSinceEpoch);
    return true;
  }

  /// Tiempo mínimo entre dos intersticiales, sea cual sea el modo de juego.
  ///
  /// Los contadores son POR MODO e independientes, así que sin esto un jugador
  /// que encadena modos (multi cada 2, duelo cada 3) podía comerse dos o tres
  /// pantallazos casi seguidos. Esto no quita anuncios en el uso normal: solo
  /// impide que se amontonen.
  static const Duration minGapBetweenInterstitials = Duration(seconds: 90);
  static const String _kLastInterstitialMs = 'ad_last_interstitial_ms';

  static Future<bool> _tooSoon(SharedPreferences prefs) async {
    final last = prefs.getInt(_kLastInterstitialMs);
    if (last == null) return false;
    final elapsed = DateTime.now().millisecondsSinceEpoch - last;
    return elapsed < minGapBetweenInterstitials.inMilliseconds;
  }

  /// Cuenta partidas de un modo y, cada [everyN], muestra un intersticial.
  /// Llamar SOLO con usuarios FREE y entre partidas (nunca durante el juego).
  ///
  /// [counterKey] guarda las partidas jugadas DESDE el último anuncio de ese
  /// modo, no el total: si el anuncio no se puede mostrar (no ha cargado, o el
  /// jugador acaba de ver otro), el turno NO se gasta y se reintenta en la
  /// partida siguiente. Antes el contador avanzaba igual y ese hueco se perdía
  /// hasta N partidas después.
  ///
  /// Usos actuales:
  ///  - Multijugador: 'ad_multi_since', everyN 2
  ///  - Individual:   'ad_solo_since',  everyN 10
  ///  - Duelo:        'ad_duel_since',  everyN 3
  static Future<void> maybeShowInterstitialEveryN({
    required String counterKey,
    required int everyN,
  }) async {
    if (everyN <= 0) return;
    final prefs = await SharedPreferences.getInstance();

    // Red de seguridad: aunque cada pantalla ya comprueba premium, un olvido
    // en una llamada nueva no debe acabar en un anuncio a quien ha pagado.
    if (prefs.getBool('is_premium') ?? false) return;

    final since = (prefs.getInt(counterKey) ?? 0) + 1;
    if (since < everyN) {
      await prefs.setInt(counterKey, since);
      return;
    }

    if (await _tooSoon(prefs)) {
      await prefs.setInt(counterKey, since); // se reintenta en la próxima
      return;
    }

    final shown = await showInterstitialAd();
    await prefs.setInt(counterKey, shown ? 0 : since);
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
