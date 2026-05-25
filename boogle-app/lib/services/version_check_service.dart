import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VersionCheckResult {
  final String localVersion;
  final String remoteVersion;
  final bool updateAvailable;

  const VersionCheckResult({
    required this.localVersion,
    required this.remoteVersion,
    required this.updateAvailable,
  });
}

class VersionCheckService {
  static const String _versionEndpoint =
      'https://letrixa.vercel.app/version.json';
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.letrixa.app';
  static const String _dismissedVersionKey = 'update_banner_dismissed_version';

  static const Duration _httpTimeout = Duration(seconds: 6);

  static String? _cachedLocalVersion;

  static String get playStoreUrl => _playStoreUrl;

  static Future<String> getLocalVersion() async {
    if (_cachedLocalVersion != null) return _cachedLocalVersion!;
    final info = await PackageInfo.fromPlatform();
    _cachedLocalVersion = info.version;
    return _cachedLocalVersion!;
  }

  static Future<VersionCheckResult?> check() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final hasNet = connectivity.any((r) => r != ConnectivityResult.none);
      if (!hasNet) return null;

      final localVersion = await getLocalVersion();

      final response = await http
          .get(Uri.parse(_versionEndpoint))
          .timeout(_httpTimeout);

      if (response.statusCode != 200) return null;

      final data = json.decode(response.body) as Map<String, dynamic>;
      final remoteVersion = (data['version'] as String?)?.trim();
      if (remoteVersion == null || remoteVersion.isEmpty) return null;

      return VersionCheckResult(
        localVersion: localVersion,
        remoteVersion: remoteVersion,
        updateAvailable: _isNewer(remoteVersion, localVersion),
      );
    } catch (e) {
      debugPrint('VersionCheckService.check failed: $e');
      return null;
    }
  }

  static Future<bool> isDismissed(String remoteVersion) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dismissedVersionKey) == remoteVersion;
  }

  static Future<void> dismiss(String remoteVersion) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dismissedVersionKey, remoteVersion);
  }

  static bool _isNewer(String remote, String local) {
    final r = _parse(remote);
    final l = _parse(local);
    for (var i = 0; i < 3; i++) {
      if (r[i] != l[i]) return r[i] > l[i];
    }
    return false;
  }

  static List<int> _parse(String version) {
    final clean = version.split('+').first.split('-').first;
    final parts = clean.split('.').map((p) {
      return int.tryParse(p) ?? 0;
    }).toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return parts;
  }
}
