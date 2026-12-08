import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_sharedPref_keys.dart';

class SharedPrefService {
  SharedPrefService._(); // private constructor

  static SharedPreferences? _prefs;

  /// Initialize SharedPreferences (call in main before runApp)
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Save a string value
  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  /// Get a string value
  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  /// Save an int value
  static Future<bool> setInt(String key, int value) async {
    return await _prefs?.setInt(key, value) ?? false;
  }

  /// Get an int value
  static int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  /// Save a bool value
  static Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  /// Get a bool value
  static bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  /// Remove a key
  static Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  /// Clear all preferences
  static Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }

}
