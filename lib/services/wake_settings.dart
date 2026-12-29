import 'package:shared_preferences/shared_preferences.dart';
import '../models/assistant_model.dart';

class WakeSettingsStore {
  static const _kBackendUrl = 'backend_url';
  static const _kMode = 'ai_mode';
  static const _kLocalEnabled = 'local_enabled';
  static const _kLocalUrl = 'local_url';
  static const _kLocalModel = 'local_model';
  static const _kCloudEnabled = 'cloud_enabled';
  static const _kCloudUrl = 'cloud_url';
  static const _kCloudModel = 'cloud_model';
  static const _kPicovoiceKey = 'picovoice_access_key';
  static const _kWakePrefix = 'wake_enabled_';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String> getString(String key, String fallback) async {
    final p = await _prefs;
    return p.getString(key) ?? fallback;
  }

  Future<void> setString(String key, String value) async {
    final p = await _prefs;
    await p.setString(key, value);
  }

  Future<bool> getBool(String key, bool fallback) async {
    final p = await _prefs;
    return p.getBool(key) ?? fallback;
  }

  Future<void> setBool(String key, bool value) async {
    final p = await _prefs;
    await p.setBool(key, value);
  }

  Future<bool> isWakeEnabled(AssistantId id) =>
      getBool('$_kWakePrefix${id.name}', true);

  Future<void> setWakeEnabled(AssistantId id, bool enabled) =>
      setBool('$_kWakePrefix${id.name}', enabled);

  static String get kBackendUrl => _kBackendUrl;
  static String get kMode => _kMode;
  static String get kLocalEnabled => _kLocalEnabled;
  static String get kLocalUrl => _kLocalUrl;
  static String get kLocalModel => _kLocalModel;
  static String get kCloudEnabled => _kCloudEnabled;
  static String get kCloudUrl => _kCloudUrl;
  static String get kCloudModel => _kCloudModel;
  static String get kPicovoiceKey => _kPicovoiceKey;
}
