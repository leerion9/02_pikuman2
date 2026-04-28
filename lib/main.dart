// 앱 진입점: 초기화(레벨CSV·AdMob·서비스)를 마치고 Flutter 앱을 실행합니다.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/services/ad_service.dart';
import 'core/services/audio_service.dart';
import 'core/services/level_progress_service.dart';
import 'core/services/settings_service.dart';
import 'features/game/logic/level_design_loader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 세로 모드 전용으로 고정
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 레벨 설계 CSV 로드 (게임 화면 진입 전에 필수)
  await loadLevelDesignsFromAsset();

  // 웹(Chrome 등)에서는 AdMob 미지원이므로 초기화·광고 서비스 등록 생략
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
    Get.put<AdService>(AdService(), permanent: true);
    await Get.find<AdService>().init();
  }

  final prefs = await SharedPreferences.getInstance();
  Get.put<LevelProgressService>(LevelProgressService(prefs), permanent: true);
  Get.put<SettingsService>(SettingsService(prefs), permanent: true);
  Get.put<AudioService>(AudioService(), permanent: true);

  // 저장된 언어 설정 적용
  Get.locale = Locale(Get.find<SettingsService>().localeCode);

  runApp(const App());
}
