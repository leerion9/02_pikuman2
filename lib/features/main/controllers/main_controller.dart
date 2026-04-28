// 메인(홈) 화면 상태: 현재 레벨 표시, 게임 진입 액션을 담당하는 GetX 컨트롤러입니다.

import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';
import '../../../core/constants/game_constants.dart';
import '../../../core/services/level_progress_service.dart';

/// 메인 화면용 컨트롤러 (다음에 플레이할 레벨 로드·표시, 게임 진입)
class MainController extends GetxController {
  MainController(this._levelProgress);

  final LevelProgressService _levelProgress;

  /// 다음에 플레이할 레벨 번호 (1~201)
  final currentLevel = 1.obs;

  @override
  void onInit() {
    super.onInit();
    _loadLevel();
  }

  /// 화면 복귀 시 레벨 갱신 (게임 클리어 후 홈으로 돌아올 때)
  @override
  void onReady() {
    super.onReady();
    _loadLevel();
  }

  /// 저장된 다음 플레이 레벨을 불러와 반영합니다.
  void _loadLevel() {
    currentLevel.value = _levelProgress.getNextPlayableLevel();
  }

  /// 확장 모드(101~200레벨) 해금 여부
  bool get isExtendedMode => _levelProgress.isExtendedMode();

  /// 표시용 총 레벨 수 (기본 100, 확장 시 200)
  int get displayTotalLevels => _levelProgress.displayTotalLevels;

  /// 모든 레벨을 완료한 상태인지 여부
  bool get isAllClear {
    final level = currentLevel.value;
    return isExtendedMode
        ? level > GameConstants.totalLevelsExtended
        : level > GameConstants.totalLevels;
  }

  /// 플레이 버튼: 현재 레벨로 게임 화면 진입
  void goToGame() {
    _loadLevel(); // 최신 레벨 갱신
    final level = currentLevel.value;

    if (isAllClear) {
      // 전 레벨 클리어 상태면 1레벨부터 다시 플레이
      _levelProgress.setNextPlayableLevel(1);
      currentLevel.value = 1;
      Get.toNamed(AppRoutes.game, arguments: 1);
    } else {
      Get.toNamed(AppRoutes.game, arguments: level);
    }
  }
}
