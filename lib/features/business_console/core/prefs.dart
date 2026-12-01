import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin stand-in for `localStorage` (loaded once in `main`, read synchronously).
class Prefs {
  Prefs._();
  static SharedPreferences? _p;
  static Future<void> init() async => _p = await SharedPreferences.getInstance();

  static Map<String, dynamic> readJson(String key) {
    try {
      final s = _p?.getString(key);
      if (s == null) return {};
      final v = jsonDecode(s);
      return v is Map<String, dynamic> ? v : {};
    } catch (_) {
      return {};
    }
  }

  static void writeJson(String key, Map<String, dynamic> value) {
    try {
      _p?.setString(key, jsonEncode(value));
    } catch (_) {}
  }

  static void remove(String key) => _p?.remove(key);
}
