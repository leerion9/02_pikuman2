// 산수 퍼즐 게임 플레이 화면: 상단 바, 경과 타이머, 퍼즐 그리드, 숫자 뱅크, 배너를 표시합니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';
import '../../../core/constants/game_constants.dart';
import '../../../core/widgets/banner_ad_widget.dart';
import '../controllers/game_controller.dart';
import 'widgets/number_bank_widget.dart';
import 'widgets/puzzle_grid_widget.dart';

/// 산수 퍼즐 게임 플레이 화면
class GamePage extends GetView<GameController> {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                _buildTimer(),
                const Expanded(child: PuzzleGridWidget()),
                const NumberBankWidget(),
                _buildBanner(),
              ],
            ),
            Obx(() => controller.showClearOverlay.value
                ? _buildClearOverlay()
                : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }

  /// 상단 바: 홈 버튼 / 레벨 표시(1/100 또는 102/200 형식) / 설정 버튼
  Widget _buildTopBar() {
    return Container(
      color: Colors.deepOrange.shade700,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: controller.goHome,
          ),
          Expanded(child: Obx(() => Center(child: _levelLabel()))),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  /// 레벨 표시 위젯 (1~100 → "X/100", 101~200 → "X/200")
  Widget _levelLabel() {
    final level = controller.currentLevel.value;
    final total = level > GameConstants.totalLevels
        ? GameConstants.totalLevelsExtended
        : GameConstants.totalLevels;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'levelProgress'.trParams({'current': '$level', 'total': '$total'}),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  /// 경과 타이머 표시 (MM:SS 형식, 최대 99:59 → 초과 시 00:00)
  Widget _buildTimer() {
    return Obx(() {
      final s = controller.state.value;
      return Container(
        width: double.infinity,
        color: Colors.deepOrange.shade50,
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          s?.formattedTime ?? '00:00',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.deepOrange.shade800,
            letterSpacing: 2,
          ),
        ),
      );
    });
  }

  /// 레벨 클리어 시 화면 위에 표시되는 초록 팝업 오버레이
  Widget _buildClearOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.green.shade700,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'congrats'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'levelClear'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _outlineBtn('home'.tr, controller.goHome),
                  const SizedBox(width: 16),
                  _filledBtn('nextLevel'.tr, controller.goNextLevel),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 외곽선 스타일 버튼 (예: 홈)
  Widget _outlineBtn(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
      ),
      child: Text(label),
    );
  }

  /// 채움 스타일 버튼 (예: 다음 레벨)
  Widget _filledBtn(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green.shade800,
      ),
      child: Text(label),
    );
  }

  /// 하단 배너 광고 영역
  Widget _buildBanner() {
    return const SafeArea(top: false, child: BannerAdWidget());
  }
}
