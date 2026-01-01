import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/game_room.dart';

class AuthProvider with ChangeNotifier {
  String? _playerName;
  String? _avatar;
  String? _playerId;
  GameLanguage _language = GameLanguage.es;
  bool _isRegistered = false;

  String? get playerName => _playerName;
  String? get avatar => _avatar;
  String? get playerId => _playerId;
  GameLanguage get language => _language;
  bool get isRegistered => _isRegistered;

  Future<void> setPlayerInfo(String name, String avatar, {GameLanguage? language}) async {
    _playerName = name;
    _avatar = avatar;
    final playerId = DateTime.now().millisecondsSinceEpoch.toString();
    _playerId = playerId;
    if (language != null) {
      _language = language;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_name', name);
    await prefs.setString('player_avatar', avatar);
    await prefs.setString('player_id', playerId);
    await prefs.setString('player_language', _languageToString(_language));
    
    notifyListeners();
  }
  
  Future<void> setLanguage(GameLanguage language) async {
    _language = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('player_language', _languageToString(language));
    notifyListeners();
  }

  Future<void> loadPlayerInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _playerName = prefs.getString('player_name');
    _avatar = prefs.getString('player_avatar');
    _playerId = prefs.getString('player_id');
    final languageStr = prefs.getString('player_language');
    if (languageStr != null) {
      _language = _languageFromString(languageStr);
    }
    notifyListeners();
  }
  
  String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.en:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
    }
  }
  
  GameLanguage _languageFromString(String language) {
    switch (language) {
      case 'en':
        return GameLanguage.en;
      case 'fr':
        return GameLanguage.fr;
      case 'es':
      default:
        return GameLanguage.es;
    }
  }

  Future<void> register(String email, String password) async {
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Crear perfil de usuario
        await Supabase.instance.client.from('profiles').insert({
          'id': response.user!.id,
          'name': _playerName,
          'avatar': _avatar,
          'total_points': 0,
          'wins': 0,
        });

        _isRegistered = true;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      _isRegistered = true;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    _isRegistered = false;
    notifyListeners();
  }
}


