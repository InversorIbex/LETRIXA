// widgets/banner_ad_widget.dart
// Banner AdMob que solo se muestra a usuarios FREE.
// Se auto-oculta si el usuario activa PREMIUM sin reiniciar la app.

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

  @override
  void initState() {
    super.initState();
    final isPremium = context.read<AuthProvider>().isPremium;
    if (!isPremium) {
      AdService.loadBannerAd(
        onLoaded: () {
          if (mounted) setState(() => _isLoaded = true);
        },
      ).then((ad) {
        if (mounted) {
          _bannerAd = ad;
        } else {
          ad?.dispose();
        }
      });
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
