// 퍼즐 그리드 템플릿 정의: S/M/L 3티어 5종 그리드의 셀 위치와 수식 구조를 정의합니다.

/// 그리드 셀의 종류: 숫자 칸, 연산자 칸, 등호 칸
enum GridCellType { number, operator, equals }

/// 그리드 내 셀 위치 타입 (행, 열)
typedef CellPos = (int, int);

/// 그리드의 개별 셀: 화면상 위치와 역할(종류)
class GridCell {
  const GridCell(this.row, this.col, this.type);

  /// 셀이 위치한 행 번호 (0부터 시작)
  final int row;

  /// 셀이 위치한 열 번호 (0부터 시작)
  final int col;

  /// 이 셀의 종류 (숫자/연산자/등호)
  final GridCellType type;
}

/// 하나의 사칙연산 수식 구조: op1 [연산자] op2 = result
class TemplateEquation {
  const TemplateEquation({
    required this.op1,
    required this.opCell,
    required this.op2,
    required this.eqCell,
    required this.result,
  });

  /// 첫 번째 피연산자 셀 위치
  final CellPos op1;

  /// 연산자 셀 위치
  final CellPos opCell;

  /// 두 번째 피연산자 셀 위치
  final CellPos op2;

  /// 등호(=) 셀 위치
  final CellPos eqCell;

  /// 결과 셀 위치
  final CellPos result;
}

/// 퍼즐 그리드 템플릿: 그리드 구조와 수식 목록을 정의합니다.
class PuzzleTemplate {
  const PuzzleTemplate({
    required this.id,
    required this.tier,
    required this.cells,
    required this.equations,
  });

  /// 템플릿 식별자 (예: 'S1', 'S2', 'M1', 'L1')
  final String id;

  /// 난이도 티어 번호 (1=Tier S, 2=Tier M, 3=Tier L)
  final int tier;

  /// 그리드 안의 모든 셀 목록 (숫자·연산자·등호 셀)
  final List<GridCell> cells;

  /// 이 템플릿에 포함된 사칙연산 수식 목록
  final List<TemplateEquation> equations;

  /// 숫자 셀 위치 목록 (빈칸 또는 프리필 대상)
  List<CellPos> get numberCellPositions => cells
      .where((c) => c.type == GridCellType.number)
      .map((c) => (c.row, c.col))
      .toList();

  /// 그리드를 화면에 그리기 위한 행 수 (최대 행+1)
  int get rowCount =>
      cells.map((c) => c.row).reduce((a, b) => a > b ? a : b) + 1;

  /// 그리드를 화면에 그리기 위한 열 수 (최대 열+1)
  int get colCount =>
      cells.map((c) => c.col).reduce((a, b) => a > b ? a : b) + 1;
}

// ─────────────────────────────────────────────────────────────────────────────
// 셀 종류 단축 상수
// ─────────────────────────────────────────────────────────────────────────────
const kCellNum = GridCellType.number;
const kCellOp = GridCellType.operator;
const kCellEq = GridCellType.equals;

// ─────────────────────────────────────────────────────────────────────────────
// S-1 템플릿: 가로 3줄 단순형 (H 수식 3개, 숫자 칸 9개)
//   □ ○ □ = □
//   □ ○ □ = □
//   □ ○ □ = □
// ─────────────────────────────────────────────────────────────────────────────
final kTemplateS1 = PuzzleTemplate(
  id: 'S1',
  tier: 1,
  cells: [
    for (int r = 0; r < 3; r++) ...[
      GridCell(r, 0, kCellNum),
      GridCell(r, 1, kCellOp),
      GridCell(r, 2, kCellNum),
      GridCell(r, 3, kCellEq),
      GridCell(r, 4, kCellNum),
    ],
  ],
  equations: [
    for (int r = 0; r < 3; r++)
      TemplateEquation(
        op1: (r, 0),
        opCell: (r, 1),
        op2: (r, 2),
        eqCell: (r, 3),
        result: (r, 4),
      ),
  ],
);

// ─────────────────────────────────────────────────────────────────────────────
// S-2 템플릿: 프레임형 (H 수식 2개 + V 수식 2개, 숫자 칸 8개)
//   □ ○ □ = □
//   ○         ○   ← 세로 연산자 (위·아래 숫자 사이)
//   □         □
//   =         =   ← 세로 등호 (중간 숫자와 결과 사이)
//   □ ○ □ = □
// ─────────────────────────────────────────────────────────────────────────────
const kTemplateS2 = PuzzleTemplate(
  id: 'S2',
  tier: 1,
  cells: [
    GridCell(0, 0, kCellNum), GridCell(0, 1, kCellOp), GridCell(0, 2, kCellNum),
    GridCell(0, 3, kCellEq), GridCell(0, 4, kCellNum),
    GridCell(1, 0, kCellOp), GridCell(1, 4, kCellOp), // ← 연산자 (위-중간 사이)
    GridCell(2, 0, kCellNum), GridCell(2, 4, kCellNum),
    GridCell(3, 0, kCellEq), GridCell(3, 4, kCellEq), // ← 등호 (중간-결과 사이)
    GridCell(4, 0, kCellNum), GridCell(4, 1, kCellOp), GridCell(4, 2, kCellNum),
    GridCell(4, 3, kCellEq), GridCell(4, 4, kCellNum),
  ],
  equations: [
    // H1: 상단 가로 수식
    TemplateEquation(
        op1: (0, 0), opCell: (0, 1), op2: (0, 2), eqCell: (0, 3), result: (0, 4)),
    // H2: 하단 가로 수식
    TemplateEquation(
        op1: (4, 0), opCell: (4, 1), op2: (4, 2), eqCell: (4, 3), result: (4, 4)),
    // V1: 왼쪽 세로 수식 (위 ○ 중간 = 아래)
    TemplateEquation(
        op1: (0, 0), opCell: (1, 0), op2: (2, 0), eqCell: (3, 0), result: (4, 0)),
    // V2: 오른쪽 세로 수식 (위 ○ 중간 = 아래)
    TemplateEquation(
        op1: (0, 4), opCell: (1, 4), op2: (2, 4), eqCell: (3, 4), result: (4, 4)),
  ],
);

// ─────────────────────────────────────────────────────────────────────────────
// M-1 템플릿: 3열×3행 격자형 (H 수식 3개 + V 수식 6개, 숫자 칸 15개)
// ─────────────────────────────────────────────────────────────────────────────
const kTemplateM1 = PuzzleTemplate(
  id: 'M1',
  tier: 2,
  cells: [
    // row 0: 상단 가로 수식
    GridCell(0, 0, kCellNum), GridCell(0, 1, kCellOp), GridCell(0, 2, kCellNum),
    GridCell(0, 3, kCellEq), GridCell(0, 4, kCellNum),
    // row 1: 세로 연산자 (위-중간 사이)
    GridCell(1, 0, kCellOp), GridCell(1, 2, kCellOp), GridCell(1, 4, kCellOp),
    // row 2: 세로 두 번째 피연산자
    GridCell(2, 0, kCellNum), GridCell(2, 2, kCellNum), GridCell(2, 4, kCellNum),
    // row 3: 세로 등호 (중간-결과 사이)
    GridCell(3, 0, kCellEq), GridCell(3, 2, kCellEq), GridCell(3, 4, kCellEq),
    // row 4: 중간 가로 수식 (세로 수식 결과와 교차)
    GridCell(4, 0, kCellNum), GridCell(4, 1, kCellOp), GridCell(4, 2, kCellNum),
    GridCell(4, 3, kCellEq), GridCell(4, 4, kCellNum),
    // row 5: 세로 연산자 (위-중간 사이)
    GridCell(5, 0, kCellOp), GridCell(5, 2, kCellOp), GridCell(5, 4, kCellOp),
    // row 6: 세로 두 번째 피연산자
    GridCell(6, 0, kCellNum), GridCell(6, 2, kCellNum), GridCell(6, 4, kCellNum),
    // row 7: 세로 등호 (중간-결과 사이)
    GridCell(7, 0, kCellEq), GridCell(7, 2, kCellEq), GridCell(7, 4, kCellEq),
    // row 8: 하단 가로 수식
    GridCell(8, 0, kCellNum), GridCell(8, 1, kCellOp), GridCell(8, 2, kCellNum),
    GridCell(8, 3, kCellEq), GridCell(8, 4, kCellNum),
  ],
  equations: [
    // 가로 수식 3개
    TemplateEquation(
        op1: (0, 0), opCell: (0, 1), op2: (0, 2), eqCell: (0, 3), result: (0, 4)),
    TemplateEquation(
        op1: (4, 0), opCell: (4, 1), op2: (4, 2), eqCell: (4, 3), result: (4, 4)),
    TemplateEquation(
        op1: (8, 0), opCell: (8, 1), op2: (8, 2), eqCell: (8, 3), result: (8, 4)),
    // 세로 수식 6개 (위 ○ 중간 = 아래)
    TemplateEquation(
        op1: (0, 0), opCell: (1, 0), op2: (2, 0), eqCell: (3, 0), result: (4, 0)),
    TemplateEquation(
        op1: (0, 2), opCell: (1, 2), op2: (2, 2), eqCell: (3, 2), result: (4, 2)),
    TemplateEquation(
        op1: (0, 4), opCell: (1, 4), op2: (2, 4), eqCell: (3, 4), result: (4, 4)),
    TemplateEquation(
        op1: (4, 0), opCell: (5, 0), op2: (6, 0), eqCell: (7, 0), result: (8, 0)),
    TemplateEquation(
        op1: (4, 2), opCell: (5, 2), op2: (6, 2), eqCell: (7, 2), result: (8, 2)),
    TemplateEquation(
        op1: (4, 4), opCell: (5, 4), op2: (6, 4), eqCell: (7, 4), result: (8, 4)),
  ],
);

// ─────────────────────────────────────────────────────────────────────────────
// L-1 템플릿: 5열×3행 격자형 (H 수식 6개 + V 수식 6개, 숫자 칸 21개)
// ─────────────────────────────────────────────────────────────────────────────
const kTemplateL1 = PuzzleTemplate(
  id: 'L1',
  tier: 3,
  cells: [
    // row 0: 상단 가로 수식 (좌·우 두 구간)
    GridCell(0, 0, kCellNum), GridCell(0, 1, kCellOp), GridCell(0, 2, kCellNum),
    GridCell(0, 3, kCellEq), GridCell(0, 4, kCellNum), GridCell(0, 5, kCellOp),
    GridCell(0, 6, kCellNum), GridCell(0, 7, kCellEq), GridCell(0, 8, kCellNum),
    // row 1: 세로 연산자 (위-중간 사이)
    GridCell(1, 0, kCellOp), GridCell(1, 4, kCellOp), GridCell(1, 8, kCellOp),
    // row 2
    GridCell(2, 0, kCellNum), GridCell(2, 4, kCellNum), GridCell(2, 8, kCellNum),
    // row 3: 세로 등호 (중간-결과 사이)
    GridCell(3, 0, kCellEq), GridCell(3, 4, kCellEq), GridCell(3, 8, kCellEq),
    // row 4: 중간 가로 수식 (좌·우 두 구간)
    GridCell(4, 0, kCellNum), GridCell(4, 1, kCellOp), GridCell(4, 2, kCellNum),
    GridCell(4, 3, kCellEq), GridCell(4, 4, kCellNum), GridCell(4, 5, kCellOp),
    GridCell(4, 6, kCellNum), GridCell(4, 7, kCellEq), GridCell(4, 8, kCellNum),
    // row 5: 세로 연산자 (위-중간 사이)
    GridCell(5, 0, kCellOp), GridCell(5, 4, kCellOp), GridCell(5, 8, kCellOp),
    // row 6
    GridCell(6, 0, kCellNum), GridCell(6, 4, kCellNum), GridCell(6, 8, kCellNum),
    // row 7: 세로 등호 (중간-결과 사이)
    GridCell(7, 0, kCellEq), GridCell(7, 4, kCellEq), GridCell(7, 8, kCellEq),
    // row 8: 하단 가로 수식 (좌·우 두 구간)
    GridCell(8, 0, kCellNum), GridCell(8, 1, kCellOp), GridCell(8, 2, kCellNum),
    GridCell(8, 3, kCellEq), GridCell(8, 4, kCellNum), GridCell(8, 5, kCellOp),
    GridCell(8, 6, kCellNum), GridCell(8, 7, kCellEq), GridCell(8, 8, kCellNum),
  ],
  equations: [
    // 가로 수식 6개 (각 행에 좌·우 두 구간)
    TemplateEquation(
        op1: (0, 0), opCell: (0, 1), op2: (0, 2), eqCell: (0, 3), result: (0, 4)),
    TemplateEquation(
        op1: (0, 4), opCell: (0, 5), op2: (0, 6), eqCell: (0, 7), result: (0, 8)),
    TemplateEquation(
        op1: (4, 0), opCell: (4, 1), op2: (4, 2), eqCell: (4, 3), result: (4, 4)),
    TemplateEquation(
        op1: (4, 4), opCell: (4, 5), op2: (4, 6), eqCell: (4, 7), result: (4, 8)),
    TemplateEquation(
        op1: (8, 0), opCell: (8, 1), op2: (8, 2), eqCell: (8, 3), result: (8, 4)),
    TemplateEquation(
        op1: (8, 4), opCell: (8, 5), op2: (8, 6), eqCell: (8, 7), result: (8, 8)),
    // 세로 수식 6개 (위 ○ 중간 = 아래)
    TemplateEquation(
        op1: (0, 0), opCell: (1, 0), op2: (2, 0), eqCell: (3, 0), result: (4, 0)),
    TemplateEquation(
        op1: (0, 4), opCell: (1, 4), op2: (2, 4), eqCell: (3, 4), result: (4, 4)),
    TemplateEquation(
        op1: (0, 8), opCell: (1, 8), op2: (2, 8), eqCell: (3, 8), result: (4, 8)),
    TemplateEquation(
        op1: (4, 0), opCell: (5, 0), op2: (6, 0), eqCell: (7, 0), result: (8, 0)),
    TemplateEquation(
        op1: (4, 4), opCell: (5, 4), op2: (6, 4), eqCell: (7, 4), result: (8, 4)),
    TemplateEquation(
        op1: (4, 8), opCell: (5, 8), op2: (6, 8), eqCell: (7, 8), result: (8, 8)),
  ],
);

/// 티어별 사용할 템플릿 목록
final kTemplatesByTier = {
  1: [kTemplateS1, kTemplateS2],
  2: [kTemplateM1],
  3: [kTemplateL1],
};
