// 설정 저장 서비스: 효과음·BGM·진동·언어 설정을 SharedPreferences에 저장·조회합니다.

import 'package:shared_preferences/shared_preferences.dart';

/// 효과음·BGM·진동·언어 설정을 로컬에 저장하고 불러오는 서비스
class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keySfx = 'settings_sfx';
  static const String _keyMusic = 'settings_music';
  static const String _keyVibration = 'settings_vibration';
  static const String _keyLocale = 'settings_locale';

  /// 언어 코드 (en, ko, es, ja). 기본값 en
  String get localeCode => _prefs.getString(_keyLocale) ?? 'en';

  /// 효과음 재생 여부 (기본값 true)
  bool get sfxEnabled => _prefs.getBool(_keySfx) ?? true;

  /// BGM(배경 음악) 재생 여부 (기본값 true)
  bool get musicEnabled => _prefs.getBool(_keyMusic) ?? true;

  /// 진동(햅틱) 사용 여부 (기본값 true)
  bool get vibrationEnabled => _prefs.getBool(_keyVibration) ?? true;

  /// 효과음 설정 저장
  Future<void> setSfxEnabled(bool value) async {
    await _prefs.setBool(_keySfx, value);
  }

  /// BGM 설정 저장
  Future<void> setMusicEnabled(bool value) async {
    await _prefs.setBool(_keyMusic, value);
  }

  /// 진동 설정 저장
  Future<void> setVibrationEnabled(bool value) async {
    await _prefs.setBool(_keyVibration, value);
  }

  /// 언어 코드 저장 (en, ko, es, ja)
  Future<void> setLocaleCode(String code) async {
    await _prefs.setString(_keyLocale, code);
  }
}
