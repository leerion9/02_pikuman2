// 설정 화면에 필요한 SettingsController를 주입하는 바인딩 파일입니다.

import 'package:get/get.dart';

import '../../../core/services/settings_service.dart';
import '../controllers/settings_controller.dart';

/// 설정 화면용 바인딩
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    final settings = Get.find<SettingsService>();
    Get.put(SettingsController(settings));
  }
}
