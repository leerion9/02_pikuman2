// 숫자 뱅크 위젯: 미입력 빈칸의 정답값 버튼 목록, Back(되돌리기)·Hint(힌트) 버튼을 표시합니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/game_controller.dart';

/// 숫자 선택 뱅크(정답 칩 목록)와 Back·Hint 액션 버튼 영역
class NumberBankWidget extends GetView<GameController> {
  const NumberBankWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = controller.state.value;
      if (s == null) return const SizedBox.shrink();

      return Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1, thickness: 1),
            _buildBank(s.bankValues),
            _buildActionRow(
              canUndo: s.inputHistory.isNotEmpty && !s.isComplete,
              hintUsed: s.hintUsed,
              isComplete: s.isComplete,
            ),
          ],
        ),
      );
    });
  }

  /// 미입력 빈칸의 정답값 칩 목록 (가로 스크롤)
  Widget _buildBank(List<int> values) {
    if (values.isEmpty) {
      return const SizedBox(height: 52);
    }
    return SizedBox(
      height: 52,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: values.map((v) => _numberChip(v)).toList(),
        ),
      ),
    );
  }

  /// 개별 숫자 선택 칩: 탭하면 선택된 빈칸에 해당 값을 입력
  Widget _numberChip(int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GestureDetector(
        onTap: () => controller.onNumberSelected(value),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44),
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.deepOrange.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.deepOrange.shade300),
          ),
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.deepOrange.shade800,
            ),
          ),
        ),
      ),
    );
  }

  /// Back 버튼(무제한 되돌리기)과 Hint 버튼(한 판 1회) 행
  Widget _buildActionRow({
    required bool canUndo,
    required bool hintUsed,
    required bool isComplete,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: [
          // 되돌리기 버튼: 직전 입력 취소 (횟수 제한 없음)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: canUndo ? controller.undoLastInput : null,
              icon: const Icon(Icons.undo, size: 18),
              label: Text('backButton'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade500,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 힌트 버튼: 미입력 빈칸 중 하나에 정답 자동 입력 (1회 한정)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: (hintUsed || isComplete) ? null : controller.useHint,
              icon: Icon(
                hintUsed ? Icons.lightbulb : Icons.lightbulb_outline,
                size: 18,
              ),
              label: Text(hintUsed ? 'hintUsed'.tr : 'hint'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade600,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade500,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
