// services/billing_service.dart
//
// Wrapper sobre el plugin `in_app_purchase` para Google Play Billing.
//
// Flujo:
//   1. init() — comprueba disponibilidad y carga el catálogo de productos
//      desde Google Play (usando los productIds configurados en
//      Play Console).
//   2. buyPremium() — lanza el sheet nativo de pago.
//   3. purchaseStream — emite eventos PurchaseDetails. Por cada compra
//      en estado `purchased`/`restored` enviamos el `purchaseToken` a la
//      edge function `validate-google-play-receipt` para validación
//      server-side. Si la validación es OK, marcamos premium y
//      `completePurchase` para liberar el "pending purchase" en Google.
//   4. restorePurchases() — para usuarios que reinstalan o cambian de
//      móvil. Re-emite las compras existentes en el purchaseStream.
//
// IMPORTANTE: NUNCA confiamos en el cliente. Sólo el server (edge
// function) decide si el usuario es premium tras verificar el recibo
// con la API de Google Play Developer.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'player_registration_service.dart';

class BillingService {
  // Product ID en Google Play Console. Debe coincidir EXACTAMENTE.
  static const String premiumProductId = 'letrixa_premium_5y';

  // Singleton
  static final BillingService _i = BillingService._();
  factory BillingService() => _i;
  BillingService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  final _supabase = Supabase.instance.client;

  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _premiumProduct;
  bool _isAvailable = false;

  // Stream público para que la UI reaccione (loading / éxito / error).
  final _statusController = StreamController<BillingStatus>.broadcast();
  Stream<BillingStatus> get statusStream => _statusController.stream;

  bool get isAvailable => _isAvailable;
  ProductDetails? get premiumProduct => _premiumProduct;

  /// Inicializa el plugin. Llamar al arrancar la app O justo antes de
  /// abrir la PremiumScreen.
  Future<void> init() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('BillingService: IAP no disponible (¿emulador sin Play Services?)');
      return;
    }

    // Suscribirse al stream de compras (compras iniciadas previamente
    // y que no se completaron, también llegan aquí al arrancar).
    _sub?.cancel();
    _sub = _iap.purchaseStream.listen(
      _onPurchasesUpdate,
      onDone: () => _sub?.cancel(),
      onError: (Object error) {
        debugPrint('BillingService: error stream compras: $error');
        _statusController.add(BillingStatus.error('purchase_stream_error'));
      },
    );

    // Cargar catálogo de productos
    await _loadProduct();
  }

  Future<void> _loadProduct() async {
    final response = await _iap.queryProductDetails({premiumProductId});
    if (response.error != null) {
      debugPrint('BillingService: error queryProductDetails: ${response.error}');
      return;
    }
    if (response.productDetails.isEmpty) {
      debugPrint('BillingService: producto $premiumProductId no encontrado en Play');
      return;
    }
    _premiumProduct = response.productDetails.first;
    debugPrint('BillingService: producto cargado → '
        '${_premiumProduct!.id} ${_premiumProduct!.price}');
  }

  /// Lanza el sheet de compra de Google Play. La validación y activación
  /// ocurren en `_onPurchasesUpdate` cuando el estado pasa a `purchased`.
  Future<bool> buyPremium() async {
    if (!_isAvailable || _premiumProduct == null) {
      _statusController.add(BillingStatus.error('product_not_available'));
      return false;
    }

    _statusController.add(BillingStatus.purchasing);

    try {
      final purchaseParam = PurchaseParam(productDetails: _premiumProduct!);
      final ok = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      return ok;
    } catch (e) {
      debugPrint('BillingService: buyPremium error: $e');
      _statusController.add(BillingStatus.error(e.toString()));
      return false;
    }
  }

  /// Re-emite las compras previas en el `purchaseStream` para que
  /// nuestra app vuelva a procesarlas (uso típico: usuario reinstala).
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;
    _statusController.add(BillingStatus.restoring);
    await _iap.restorePurchases();
  }

  void _onPurchasesUpdate(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      switch (p.status) {
        case PurchaseStatus.pending:
          _statusController.add(BillingStatus.pending);
          break;
        case PurchaseStatus.canceled:
          if (p.pendingCompletePurchase) await _iap.completePurchase(p);
          _statusController.add(BillingStatus.cancelled);
          break;
        case PurchaseStatus.error:
          if (p.pendingCompletePurchase) await _iap.completePurchase(p);
          debugPrint('BillingService: error en compra: ${p.error}');
          _statusController.add(BillingStatus.error(
              p.error?.message ?? 'purchase_error'));
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _validateAndActivate(p);
          break;
      }
    }
  }

  Future<void> _validateAndActivate(PurchaseDetails p) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final playerId = prefs.getString('player_id') ?? '';
      final deviceId = await PlayerRegistrationService.getDeviceId();

      // Server-side: verificar el recibo con Google Play Developer API.
      // La edge function se encarga de marcar premium en BD si todo es OK.
      final response = await _supabase.functions.invoke(
        'validate-google-play-receipt',
        body: {
          'product_id':     p.productID,
          'purchase_token': p.verificationData.serverVerificationData,
          'player_id':      playerId,
          'device_id':      deviceId,
        },
      );

      if (response.status != 200) {
        final err = (response.data as Map?)?['error']?.toString() ?? 'validation_failed';
        debugPrint('BillingService: validación fallida: $err');
        _statusController.add(BillingStatus.error(err));
        // No marcamos completePurchase — Google reintentará y nuestro
        // server podrá validar más tarde.
        return;
      }

      // Marcar premium localmente
      await prefs.setBool('is_premium', true);
      await prefs.setString('premium_transaction_id', p.purchaseID ?? '');
      // 5 años desde el momento de la activación
      final expires = DateTime.now().add(const Duration(days: 365 * 5));
      await prefs.setString('premium_expires_at', expires.toIso8601String());

      // Liberar el purchase pendiente en Google
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }

      _statusController.add(BillingStatus.success);
    } catch (e) {
      debugPrint('BillingService: error _validateAndActivate: $e');
      _statusController.add(BillingStatus.error(e.toString()));
    }
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _statusController.close();
  }
}

/// Estado del flujo de compra para que la UI lo refleje.
class BillingStatus {
  final BillingState state;
  final String? errorCode;

  const BillingStatus._(this.state, [this.errorCode]);

  static const BillingStatus purchasing = BillingStatus._(BillingState.purchasing);
  static const BillingStatus pending    = BillingStatus._(BillingState.pending);
  static const BillingStatus cancelled  = BillingStatus._(BillingState.cancelled);
  static const BillingStatus restoring  = BillingStatus._(BillingState.restoring);
  static const BillingStatus success    = BillingStatus._(BillingState.success);
  factory BillingStatus.error(String code) => BillingStatus._(BillingState.error, code);
}

enum BillingState { purchasing, pending, cancelled, restoring, success, error }
