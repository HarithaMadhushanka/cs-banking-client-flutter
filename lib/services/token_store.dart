import 'package:shared_preferences/shared_preferences.dart';

class TokenStore {
  static const _kTokenKey = 'opaque_access_token';
  static const _kEmailKey = 'user_email';

  Future<void> saveToken(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kTokenKey, token);
  }

  Future<String?> getToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kTokenKey);
  }

  Future<void> saveEmail(String email) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kEmailKey, email);
  }

  Future<String?> getEmail() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kEmailKey);
  }

  Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kTokenKey);
    await sp.remove(_kEmailKey);
  }
}
