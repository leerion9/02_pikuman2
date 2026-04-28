// 산수 퍼즐 그리드 위젯: 템플릿에 따라 숫자·연산자·등호 셀을 배치하고 빈칸 탭 이벤트를 처리합니다.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/game_controller.dart';
import '../../logic/puzzle_state.dart';
import '../../logic/puzzle_templates.dart';

/// 퍼즐 그리드를 행·열 구조로 렌더링하는 위젯
class PuzzleGridWidget extends GetView<GameController> {
  const PuzzleGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = controller.state.value;
      if (s == null) {
        return const Center(child: CircularProgressIndicator());
      }

      final template = s.grid.template;
      final rowCount = template.rowCount;
      final colCount = template.colCount;

      // 셀 위치(행,열) → GridCell 조회 맵 구성
      final cellMap = <String, GridCell>{};
      for (final c in template.cells) {
        cellMap['${c.row},${c.col}'] = c;
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          // 행·열 수에 맞춰 가능한 최대 정사각형 셀 크기 계산
          final cellSize = min(
            constraints.maxWidth / colCount,
            constraints.maxHeight / rowCount,
          );

          return Container(
            color: Colors.grey.shade50,
            alignment: Alignment.center,
            child: SizedBox(
              width: cellSize * colCount,
              height: cellSize * rowCount,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(rowCount, (row) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(colCount, (col) {
                      final cell = cellMap['$row,$col'];
                      // 셀이 없는 위치는 같은 크기의 빈 공간으로 채움
                      if (cell == null) {
                        return SizedBox(width: cellSize, height: cellSize);
                      }
                      return _buildCell(cell, s, cellSize);
                    }),
                  );
                }),
              ),
            ),
          );
        },
      );
    });
  }

  /// 셀 종류(숫자·연산자·등호)에 맞는 위젯을 반환합니다.
  Widget _buildCell(GridCell cell, PuzzleState s, double cellSize) {
    final posKey = '${cell.row},${cell.col}';

    // 연산자 셀: 연산자 기호(+, -, ×, ÷) 텍스트만 표시
    if (cell.type == GridCellType.operator) {
      final op = s.grid.operators[posKey] ?? '?';
      return SizedBox(
        width: cellSize,
        height: cellSize,
        child: Center(
          child: Text(
            op,
            style: TextStyle(
              fontSize: cellSize * 0.40,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    // 등호 셀: '=' 텍스트만 표시
    if (cell.type == GridCellType.equals) {
      return SizedBox(
        width: cellSize,
        height: cellSize,
        child: Center(
          child: Text(
            '=',
            style: TextStyle(
              fontSize: cellSize * 0.40,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      );
    }

    // 숫자 셀: 빈칸 여부에 따라 다르게 렌더링
    final isBlank = s.grid.blankCells.contains(posKey);
    if (!isBlank) {
      return _buildPrefilledCell(posKey, s, cellSize);
    }
    return _buildBlankCell(posKey, s, cellSize);
  }

  /// 프리필 숫자 셀: 정답이 미리 표시된 읽기 전용 칸 (흰 배경, 얇은 테두리)
  Widget _buildPrefilledCell(String posKey, PuzzleState s, double cellSize) {
    final val = s.grid.numberValues[posKey] ?? 0;
    return SizedBox(
      width: cellSize,
      height: cellSize,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey.shade200),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            child: Text(
              '$val',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 빈칸 숫자 셀: 상태(선택·정답·오답·미입력)에 따라 테두리·배경색 변경, 탭 시 선택
  Widget _buildBlankCell(String posKey, PuzzleState s, double cellSize) {
    final status = s.getBlankStatus(posKey);
    final inputVal = s.userInputs[posKey];

    Color borderColor;
    Color bgColor;
    Color textColor;

    switch (status) {
      case BlankCellStatus.selected:
        // 선택 중인 빈칸: 초록색 테두리
        borderColor = Colors.green.shade600;
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
      case BlankCellStatus.correct:
      case BlankCellStatus.partialCorrect:
        // 수식이 성립하는 정답 입력: 파란색 테두리
        borderColor = Colors.blue.shade500;
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade800;
      case BlankCellStatus.wrong:
        // 수식에 맞지 않는 오답 입력: 빨간색 테두리
        borderColor = Colors.red.shade500;
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
      case BlankCellStatus.empty:
        // 아직 입력 안 된 빈칸: 회색 테두리
        borderColor = Colors.grey.shade400;
        bgColor = Colors.grey.shade100;
        textColor = Colors.black87;
    }

    return GestureDetector(
      onTap: () => controller.onBlankTapped(posKey),
      child: SizedBox(
        width: cellSize,
        height: cellSize,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: borderColor, width: 2),
            ),
            alignment: Alignment.center,
            child: inputVal != null
                ? FittedBox(
                    child: Text(
                      '$inputVal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
