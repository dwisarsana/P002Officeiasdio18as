import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String keyHistory = 'history_items';
  static const String keyThemeMode = 'theme_mode';
  static const String keyResortMode = 'resort_mode';
  static const String keyIsPremium = 'is_premium_mock';
  static const String keySelectedBathroomStyle = 'selected_bathroom_style';
  static const String keySelectedDecorType = 'selected_decor_type';
  static const String keySelectedFlooringMaterial = 'selected_flooring_material';
  static const String keyLightingMode = 'lighting_mode';
  static const String keyNaturalLight = 'natural_light';
  // Legacy aliases
  static const String keySelectedPoolStyle = keySelectedBathroomStyle;
  static const String keySelectedWaterType = keySelectedDecorType;
  static const String keySelectedTileMaterial = keySelectedFlooringMaterial;
  static const String keyWaterClarity = keyNaturalLight;


  // Generic Getters/Setters
  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  String? getString(String key) {
    return _prefs?.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  Future<void> setDouble(String key, double value) async {
    await _prefs?.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs?.getDouble(key);
  }

  // History Management
  Future<void> saveHistoryItem(Map<String, dynamic> item) async {
    List<String> currentHistory = _prefs?.getStringList(keyHistory) ?? [];
    currentHistory.add(jsonEncode(item));
    await _prefs?.setStringList(keyHistory, currentHistory);
  }

  List<Map<String, dynamic>> getHistory() {
    List<String> historyStrings = _prefs?.getStringList(keyHistory) ?? [];
    return historyStrings.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  Future<void> clearHistory() async {
    await _prefs?.remove(keyHistory);
  }

  Future<void> deleteHistoryItem(String id) async {
    List<String> currentHistory = _prefs?.getStringList(keyHistory) ?? [];
    currentHistory.removeWhere((itemString) {
      final map = jsonDecode(itemString) as Map<String, dynamic>;
      return map['id'] == id;
    });
    await _prefs?.setStringList(keyHistory, currentHistory);
  }
}
