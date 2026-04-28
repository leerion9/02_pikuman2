// 메인(홈) 화면 UI: 현재 레벨 표시, 플레이 버튼으로 게임 진입, 설정 버튼을 제공하는 페이지입니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';
import '../../../core/widgets/banner_ad_widget.dart';
import '../controllers/main_controller.dart';

/// 메인(홈) 화면: 레벨 표시 및 게임 진입
class MainPage extends GetView<MainController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCharacterImage(context),
                  const SizedBox(height: 16),
                  _buildContent(context),
                ],
              ),
            ),
            _buildBanner(context),
          ],
        ),
      ),
    );
  }

  /// 상단 타이틀·설정 버튼
  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'appTitle'.tr,
              maxLines: 2,
              softWrap: true,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange.shade700,
                  ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  /// 캐릭터 이미지 (화면 높이 약 35%)
  Widget _buildCharacterImage(BuildContext context) {
    final imageHeight = MediaQuery.of(context).size.height * 0.35;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Image.asset(
          'assets/images/pikuman_back.png',
          fit: BoxFit.contain,
          height: imageHeight,
          // 이미지 파일이 없으면 빈 공간으로 대체
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// 중앙: 현재 레벨 표시 + 플레이 버튼
  Widget _buildContent(BuildContext context) {
    return Obx(() {
      final level = controller.currentLevel.value;
      final total = controller.displayTotalLevels;
      final allClear = controller.isAllClear;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 레벨 표시 박스
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Text(
              allClear
                  ? 'allLevelsClear'.tr
                  : 'currentLevel'
                      .trParams({'current': '$level', 'total': '$total'}),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          const SizedBox(height: 32),
          // 플레이 버튼
          ElevatedButton.icon(
            onPressed: controller.goToGame,
            icon: const Icon(Icons.play_arrow),
            label: Text(allClear ? 'playAgain'.tr : 'play'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    });
  }

  /// 하단 배너 광고 영역
  Widget _buildBanner(BuildContext context) {
    return const SafeArea(top: false, child: BannerAdWidget());
  }
}
