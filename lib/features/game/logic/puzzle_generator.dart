// 산수 퍼즐 숫자 생성기: 제약 조건을 만족하는 값을 백트래킹/재시도 방식으로 생성합니다.

import 'dart:math';

import 'level_design_loader.dart';
import 'puzzle_templates.dart';

/// 생성된 퍼즐 그리드: 템플릿 + 숫자값 + 연산자 + 빈칸 위치
class PuzzleGrid {
  const PuzzleGrid({
    required this.template,
    required this.numberValues,
    required this.operators,
    required this.blankCells,
  });

  /// 이 퍼즐에서 사용한 템플릿
  final PuzzleTemplate template;

  /// 모든 숫자 셀 위치 → 정답 값 (예: '0,0' → 6)
  final Map<String, int> numberValues;

  /// 모든 연산자 셀 위치 → 연산자 문자 (예: '0,1' → '+')
  final Map<String, String> operators;

  /// 빈칸(사용자가 채워야 함) 숫자 셀 위치 집합
  final Set<String> blankCells;

  /// 셀 위치를 문자열 키로 변환하는 헬퍼 (예: (0,2) → '0,2')
  static String posKey(int row, int col) => '$row,$col';

  /// 현재 미입력 빈칸 값 목록을 오름차순으로 반환 (숫자 뱅크 표시용)
  List<int> blankAnswers(Set<String> filled) {
    final vals = blankCells
        .where((k) => !filled.contains(k))
        .map((k) => numberValues[k]!)
        .toList()
      ..sort();
    return vals;
  }
}

/// 산수 퍼즐 값 생성기
///
/// 각 템플릿에 맞는 계산 순서에 따라 숫자를 생성하며,
/// 제약 조건(양수, 정수, 범위 내, 나머지 없는 나눗셈)이 충족될 때까지 재시도합니다.
class PuzzleGenerator {
  PuzzleGenerator({Random? random}) : _rand = random ?? Random();

  final Random _rand;

  /// 레벨 설정에 맞는 퍼즐 그리드를 생성합니다. 최대 2000회 시도 후 null 반환.
  PuzzleGrid? generate(PuzzleTemplate template, LevelConfig config) {
    for (int attempt = 0; attempt < 2000; attempt++) {
      final result = _tryGenerate(template, config);
      if (result != null) return result;
    }
    return null;
  }

  PuzzleGrid? _tryGenerate(PuzzleTemplate template, LevelConfig config) {
    final values = <String, int>{};
    final operators = <String, String>{};

    // 모든 연산자 셀에 랜덤 연산자 배정
    for (final cell in template.cells) {
      if (cell.type == GridCellType.operator) {
        final ops = config.allowedOperations;
        operators[PuzzleGrid.posKey(cell.row, cell.col)] =
            ops[_rand.nextInt(ops.length)];
      }
    }

    // 템플릿별 계산 순서로 숫자 값 생성
    try {
      switch (template.id) {
        case 'S1':
          _fillS1(template, config, values, operators);
        case 'S2':
          _fillS2(template, config, values, operators);
        case 'M1':
          _fillM1(template, config, values, operators);
        case 'L1':
          _fillL1(template, config, values, operators);
        default:
          return null;
      }
    } catch (_) {
      return null;
    }

    // 모든 숫자 셀이 채워졌는지 확인
    for (final pos in template.numberCellPositions) {
      if (!values.containsKey(PuzzleGrid.posKey(pos.$1, pos.$2))) return null;
    }

    // 빈칸 랜덤 선택
    final allCells = List<CellPos>.from(template.numberCellPositions)
      ..shuffle(_rand);
    final blankCount = config.numberBlanks.clamp(1, allCells.length);
    final blankCells = allCells
        .take(blankCount)
        .map((p) => PuzzleGrid.posKey(p.$1, p.$2))
        .toSet();

    return PuzzleGrid(
      template: template,
      numberValues: values,
      operators: operators,
      blankCells: blankCells,
    );
  }

  // ─────────────────────────── 공통 헬퍼 ────────────────────────────────────

  /// 설정 범위 내 랜덤 정수를 반환합니다.
  int _randVal(LevelConfig cfg) =>
      cfg.minValue + _rand.nextInt(cfg.maxValue - cfg.minValue + 1);

  /// 연산자를 적용해 결과를 반환합니다. 유효하지 않으면 예외를 발생시킵니다.
  int _applyOp(String op, int op1, int op2, LevelConfig cfg) {
    late final int result;
    switch (op) {
      case '+':
        result = op1 + op2;
      case '-':
        result = op1 - op2;
        if (result <= 0) throw StateError('음수 또는 0 결과');
      case '×':
        result = op1 * op2;
      case '÷':
        if (op2 == 0 || op1 % op2 != 0) throw StateError('나머지 있는 나눗셈');
        result = op1 ~/ op2;
        if (result <= 0) throw StateError('0 결과');
      default:
        throw StateError('알 수 없는 연산자: $op');
    }
    if (result < cfg.minValue) throw StateError('결과 범위 초과 (min)');
    if (result > cfg.maxValue) throw StateError('결과 범위 초과 (max)');
    return result;
  }

  /// op1 OP op2 = result 에서 op2를 역산합니다. 유효하지 않으면 예외를 발생시킵니다.
  int _solveOp2(String op, int op1, int result, LevelConfig cfg) {
    late final int op2;
    switch (op) {
      case '+':
        op2 = result - op1;
      case '-':
        op2 = op1 - result;
      case '×':
        if (result % op1 != 0) throw StateError('역산 나눠지지 않음');
        op2 = result ~/ op1;
      case '÷':
        // op1 ÷ op2 = result → op2 = op1 / result
        if (op1 % result != 0) throw StateError('역산 나눠지지 않음');
        op2 = op1 ~/ result;
      default:
        throw StateError('알 수 없는 연산자: $op');
    }
    if (op2 <= 0) throw StateError('역산 결과가 0 또는 음수');
    if (op2 < cfg.minValue) throw StateError('역산 범위 초과 (min)');
    if (op2 > cfg.maxValue) throw StateError('역산 범위 초과 (max)');
    return op2;
  }

  String _op(Map<String, String> ops, CellPos pos) =>
      ops[PuzzleGrid.posKey(pos.$1, pos.$2)]!;

  void _set(Map<String, int> v, CellPos pos, int val) =>
      v[PuzzleGrid.posKey(pos.$1, pos.$2)] = val;

  int _get(Map<String, int> v, CellPos pos) =>
      v[PuzzleGrid.posKey(pos.$1, pos.$2)]!;

  /// 수식의 result 셀 값을 계산해 저장합니다.
  void _computeResult(TemplateEquation eq, Map<String, int> v,
      Map<String, String> ops, LevelConfig cfg) {
    _set(v, eq.result, _applyOp(_op(ops, eq.opCell), _get(v, eq.op1),
        _get(v, eq.op2), cfg));
  }

  /// 수식에서 op2 셀 값을 역산해 저장합니다 (op1과 result가 이미 알려진 경우).
  void _computeOp2(TemplateEquation eq, Map<String, int> v,
      Map<String, String> ops, LevelConfig cfg) {
    _set(v, eq.op2,
        _solveOp2(_op(ops, eq.opCell), _get(v, eq.op1), _get(v, eq.result), cfg));
  }

  // ─────────────────────────── 템플릿별 값 생성 ─────────────────────────────

  /// S-1: 3개의 독립 가로 수식 (교차점 없음)
  void _fillS1(PuzzleTemplate t, LevelConfig cfg, Map<String, int> v,
      Map<String, String> ops) {
    for (final eq in t.equations) {
      _set(v, eq.op1, _randVal(cfg));
      _set(v, eq.op2, _randVal(cfg));
      _computeResult(eq, v, ops, cfg);
    }
  }

  /// S-2: 프레임형 (2H + 2V, 코너 4개 교차점)
  void _fillS2(PuzzleTemplate t, LevelConfig cfg, Map<String, int> v,
      Map<String, String> ops) {
    final h1 = t.equations[0]; // (0,0) op (0,2) = (0,4)
    final h2 = t.equations[1]; // (4,0) op (4,2) = (4,4)
    final v1 = t.equations[2]; // (0,0) op (2,0) = (4,0)
    final v2 = t.equations[3]; // (0,4) op (2,4) = (4,4)

    _set(v, (0, 0), _randVal(cfg)); // 자유 배정
    _set(v, (0, 2), _randVal(cfg)); // 자유 배정
    _computeResult(h1, v, ops, cfg); // (0,4) 계산
    _set(v, (2, 0), _randVal(cfg)); // 자유 배정
    _computeResult(v1, v, ops, cfg); // (4,0) 계산
    _set(v, (4, 2), _randVal(cfg)); // 자유 배정
    _computeResult(h2, v, ops, cfg); // (4,4) 계산
    _computeOp2(v2, v, ops, cfg); // (2,4) 역산
  }

  /// M-1: 3열×3행 격자형 (3H + 6V, 교차점 다수)
  void _fillM1(PuzzleTemplate t, LevelConfig cfg, Map<String, int> v,
      Map<String, String> ops) {
    final h1 = t.equations[0];
    final h2 = t.equations[1];
    final h3 = t.equations[2];
    final v1l = t.equations[3]; // col 0, 위 구간
    final v1m = t.equations[4]; // col 2, 위 구간
    final v1r = t.equations[5]; // col 4, 위 구간
    final v2l = t.equations[6]; // col 0, 아래 구간
    final v2m = t.equations[7]; // col 2, 아래 구간
    final v2r = t.equations[8]; // col 4, 아래 구간

    _set(v, (0, 0), _randVal(cfg));
    _set(v, (0, 2), _randVal(cfg));
    _computeResult(h1, v, ops, cfg); // (0,4)
    _set(v, (2, 0), _randVal(cfg));
    _computeResult(v1l, v, ops, cfg); // (4,0)
    _set(v, (2, 4), _randVal(cfg));
    _computeResult(v1r, v, ops, cfg); // (4,4)
    _computeOp2(h2, v, ops, cfg); // (4,2) 역산
    _computeOp2(v1m, v, ops, cfg); // (2,2) 역산
    _set(v, (6, 0), _randVal(cfg));
    _computeResult(v2l, v, ops, cfg); // (8,0)
    _set(v, (6, 4), _randVal(cfg));
    _computeResult(v2r, v, ops, cfg); // (8,4)
    _computeOp2(h3, v, ops, cfg); // (8,2) 역산
    _computeOp2(v2m, v, ops, cfg); // (6,2) 역산
  }

  /// L-1: 5열×3행 격자형 (6H + 6V, 교차점 다수)
  void _fillL1(PuzzleTemplate t, LevelConfig cfg, Map<String, int> v,
      Map<String, String> ops) {
    final h1a = t.equations[0]; // row 0, 왼쪽
    final h1b = t.equations[1]; // row 0, 오른쪽
    final h2a = t.equations[2]; // row 4, 왼쪽
    final h2b = t.equations[3]; // row 4, 오른쪽
    final h3a = t.equations[4]; // row 8, 왼쪽
    final h3b = t.equations[5]; // row 8, 오른쪽
    final v1l = t.equations[6]; // col 0, 위 구간
    final v1m = t.equations[7]; // col 4, 위 구간
    final v1r = t.equations[8]; // col 8, 위 구간
    final v2l = t.equations[9]; // col 0, 아래 구간
    final v2m = t.equations[10]; // col 4, 아래 구간
    final v2r = t.equations[11]; // col 8, 아래 구간

    _set(v, (0, 0), _randVal(cfg));
    _set(v, (0, 2), _randVal(cfg));
    _computeResult(h1a, v, ops, cfg); // (0,4)
    _set(v, (0, 6), _randVal(cfg));
    _computeResult(h1b, v, ops, cfg); // (0,8)
    _set(v, (2, 0), _randVal(cfg));
    _computeResult(v1l, v, ops, cfg); // (4,0)
    _set(v, (2, 4), _randVal(cfg));
    _computeResult(v1m, v, ops, cfg); // (4,4)
    _set(v, (2, 8), _randVal(cfg));
    _computeResult(v1r, v, ops, cfg); // (4,8)
    _computeOp2(h2a, v, ops, cfg); // (4,2) 역산
    _computeOp2(h2b, v, ops, cfg); // (4,6) 역산
    _set(v, (6, 0), _randVal(cfg));
    _computeResult(v2l, v, ops, cfg); // (8,0)
    _set(v, (6, 4), _randVal(cfg));
    _computeResult(v2m, v, ops, cfg); // (8,4)
    _set(v, (6, 8), _randVal(cfg));
    _computeResult(v2r, v, ops, cfg); // (8,8)
    _computeOp2(h3a, v, ops, cfg); // (8,2) 역산
    _computeOp2(h3b, v, ops, cfg); // (8,6) 역산
  }
}
