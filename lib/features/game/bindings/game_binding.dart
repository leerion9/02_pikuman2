// 게임 플레이 화면에 필요한 GameController를 주입하는 바인딩 파일입니다.

import 'package:get/get.dart';

import '../controllers/game_controller.dart';

/// 게임 화면용 바인딩
class GameBinding extends Bindings {
  @override
  void dependencies() {
    // 라우트 arguments로 레벨 번호를 받되, 없으면 1레벨부터 시작
    final arg = Get.arguments;
    final levelIndex = arg is int ? arg : 1;
    Get.put(GameController(initialLevel: levelIndex));
  }
}

