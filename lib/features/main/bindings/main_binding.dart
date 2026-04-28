// 메인(홈) 화면에 필요한 MainController를 주입하는 바인딩 파일입니다.

import 'package:get/get.dart';

import '../../../core/services/level_progress_service.dart';
import '../controllers/main_controller.dart';

/// 메인 화면용 바인딩
class MainBinding extends Bindings {
  @override
  void dependencies() {
    final levelProgress = Get.find<LevelProgressService>();
    Get.put(MainController(levelProgress));
  }
}
