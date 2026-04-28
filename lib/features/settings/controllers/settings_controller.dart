// 설정 화면 상태: 효과음·BGM·진동 스위치 값을 서비스와 동기화하는 GetX 컨트롤러입니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/settings_service.dart';

/// 설정 화면용 컨트롤러 (토글 값 표시·저장, BGM on/off 연동)
class SettingsController extends GetxController {
  SettingsController(this._settings);

  final SettingsService _settings;

  /// 효과음 on/off 상태
  final sfxEnabled = true.obs;

  /// BGM(배경 음악) on/off 상태
  final musicEnabled = true.obs;

  /// 진동(햅틱) on/off 상태
  final vibrationEnabled = true.obs;

  /// 현재 선택된 언어 코드 (en / ko / es / ja)
  final selectedLocaleCode = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  /// 저장된 설정값을 불러와 각 Observable에 반영합니다.
  void _load() {
    sfxEnabled.value = _settings.sfxEnabled;
    musicEnabled.value = _settings.musicEnabled;
    vibrationEnabled.value = _settings.vibrationEnabled;
    selectedLocaleCode.value = _settings.localeCode;
  }

  /// 언어 변경 후 저장 및 앱 로케일 즉시 적용
  Future<void> setLocale(String code) async {
    await _settings.setLocaleCode(code);
    selectedLocaleCode.value = code;
    Get.updateLocale(Locale(code));
  }

  /// 효과음 토글 후 저장
  void setSfx(bool value) {
    sfxEnabled.value = value;
    _settings.setSfxEnabled(value);
  }

  /// BGM 토글 후 저장, AudioService에 즉시 반영
  void setMusic(bool value) {
    musicEnabled.value = value;
    _settings.setMusicEnabled(value);
    try {
      final audio = Get.find<AudioService>();
      if (value) {
        audio.resumeBgm();
      } else {
        audio.pauseBgm();
      }
    } catch (_) {}
  }

  /// 진동 토글 후 저장
  void setVibration(bool value) {
    vibrationEnabled.value = value;
    _settings.setVibrationEnabled(value);
  }

  /// 뒤로 가기 (이전 화면으로)
  void back() {
    Get.back();
  }
}
