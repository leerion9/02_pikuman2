// 레벨 완료 화면: 100레벨 클리어(도전 계속 선택 화면) 또는 200레벨 완전 클리어 화면을 표시합니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';
import '../../../core/constants/game_constants.dart';
import '../../../core/services/level_progress_service.dart';

/// 레벨 완료 축하 화면.
/// 라우트 arguments가 true이면 200레벨 완전 클리어, false이면 100레벨 클리어 화면을 표시합니다.
class CompletionPage extends StatelessWidget {
  const CompletionPage({super.key});

  @override
  Widget build(BuildContext context) {
    // true = 200레벨 전체 완료, false = 100레벨 완료 (확장 도전 가능)
    final isFinalClear = Get.arguments == true;

    return Scaffold(
      backgroundColor: isFinalClear ? Colors.blue.shade50 : Colors.blue.shade50,
      body: SafeArea(
        child: Center(
          child: isFinalClear
              ? _buildFinalClearContent(context)
              : _buildLevel100ClearContent(context),
        ),
      ),
    );
  }

  // ─────────────────────────── 100레벨 완료 화면 ────────────────────────────

  /// 100레벨 완료: "계속 도전하시겠습니까?" 메시지와 Home / Try 버튼
  Widget _buildLevel100ClearContent(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'completion100Title'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'completion100Message'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 홈으로 돌아가기
              OutlinedButton(
                onPressed: () => Get.offAllNamed(AppRoutes.main),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                child: Text('home'.tr),
              ),
              const SizedBox(width: 16),
              // 확장 모드 해금 후 101레벨부터 도전
              ElevatedButton(
                onPressed: _onTryExtended,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue.shade800,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                child: Text('completionTryButton'.tr),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Try 버튼 액션: 확장 모드 해금 → 101레벨 시작
  void _onTryExtended() {
    try {
      final progress = Get.find<LevelProgressService>();
      progress.unlockExtendedMode().then((_) {
        Get.offAllNamed(
          AppRoutes.game,
          arguments: GameConstants.totalLevels + 1,
        );
      });
    } catch (_) {
      Get.offAllNamed(AppRoutes.main);
    }
  }

  // ─────────────────────────── 200레벨 완전 클리어 화면 ─────────────────────

  /// 200레벨 완전 클리어: 축하 메시지와 Home 버튼만 표시
  Widget _buildFinalClearContent(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade700,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎉🏆🎉', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'completion200Title'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'completion200Message'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 36),
          ElevatedButton(
            onPressed: () => Get.offAllNamed(AppRoutes.main),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepPurple.shade800,
              padding:
                  const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            child: Text('home'.tr),
          ),
        ],
      ),
    );
  }
}
