// widgets/banner_ad_widget.dart
// Banner AdMob que solo se muestra a usuarios FREE.
// Se auto-oculta si el usuario activa PREMIUM sin reiniciar la app.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _requested = false;

  // La carga va en didChangeDependencies y no en initState porque el tamaño
  // adaptativo necesita el ancho real de la pantalla (MediaQuery), que en
  // initState todavía no está disponible. `_requested` evita recargarlo cada
  // vez que cambie una dependencia.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    if (context.read<AuthProvider>().isPremium) return;
    unawaited(_load(MediaQuery.sizeOf(context).width.truncate()));
  }

  Future<void> _load(int screenWidth) async {
    // Banner anclado adaptativo: ocupa el ancho del dispositivo con la altura
    // que Google considera óptima para ese ancho. En móvil se parece al de
    // siempre; en tablet deja de ser un recuadro perdido en la barra. Si el
    // SDK no sabe darlo, se sigue con el clásico.
    final adaptive =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      screenWidth,
    );
    if (!mounted) return;

    final ad = await AdService.loadBannerAd(
      size: adaptive,
      onLoaded: () {
        if (mounted) setState(() => _isLoaded = true);
      },
    );
    if (mounted) {
      _bannerAd = ad;
    } else {
      ad?.dispose();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = context.watch<AuthProvider>().isPremium;

    if (isPremium || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
