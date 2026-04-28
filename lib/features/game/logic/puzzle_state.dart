import 'puzzle_generator.dart';

enum BlankCellStatus {
  empty,
  selected,
  partialCorrect,
  correct,
  wrong,
}

class PuzzleState {
  const PuzzleState({
    required this.grid,
    required this.userInputs,
    this.selectedBlankKey,
    required this.inputHistory,
    required this.remainingBankValues,
    this.hintUsed = false,
    this.elapsedSeconds = 0,
    this.timerStopped = false,
    this.isComplete = false,
  });

  final PuzzleGrid grid;
  final Map<String, int> userInputs;
  final String? selectedBlankKey;
  final List<String> inputHistory;

  /// 뱅크에 남아있는 숫자 목록 (레벨 시작 시 모든 빈칸의 정답값으로 초기화, 정렬됨)
  /// 사용자가 숫자를 입력하면 해당 값을 이 목록에서 제거하고, Back 시 복원합니다.
  final List<int> remainingBankValues;

  final bool hintUsed;
  final int elapsedSeconds;
  final bool timerStopped;
  final bool isComplete;

  String get formattedTime {
    if (elapsedSeconds > 5999) return '00:00';
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// 현재 뱅크에 남아있는 숫자 목록 (사용자가 입력한 순서대로 소비됨)
  List<int> get bankValues => List.unmodifiable(remainingBankValues);

  BlankCellStatus getBlankStatus(String cellKey) {
    if (!grid.blankCells.contains(cellKey)) return BlankCellStatus.empty;
    if (cellKey == selectedBlankKey) return BlankCellStatus.selected;

    final inputVal = userInputs[cellKey];
    if (inputVal == null) return BlankCellStatus.empty;

    bool anyViolated = false;
    bool anyComplete = false;

    for (final eq in grid.template.equations) {
      final eqCells = [
        PuzzleGrid.posKey(eq.op1.$1, eq.op1.$2),
        PuzzleGrid.posKey(eq.op2.$1, eq.op2.$2),
        PuzzleGrid.posKey(eq.result.$1, eq.result.$2),
      ];
      if (!eqCells.contains(cellKey)) continue;

      final v1 = _cellValue(PuzzleGrid.posKey(eq.op1.$1, eq.op1.$2));
      final v2 = _cellValue(PuzzleGrid.posKey(eq.op2.$1, eq.op2.$2));
      final vr = _cellValue(PuzzleGrid.posKey(eq.result.$1, eq.result.$2));

      if (v1 == null || v2 == null || vr == null) continue;

      anyComplete = true;
      final op = grid.operators[PuzzleGrid.posKey(eq.opCell.$1, eq.opCell.$2)]!;
      if (!_equationHolds(v1, op, v2, vr)) {
        anyViolated = true;
        break;
      }
    }

    if (anyViolated) return BlankCellStatus.wrong;
    if (anyComplete) return BlankCellStatus.correct;
    return BlankCellStatus.partialCorrect;
  }

  bool checkComplete() {
    if (!grid.blankCells.every((k) => userInputs.containsKey(k))) return false;

    for (final eq in grid.template.equations) {
      final v1 = _cellValue(PuzzleGrid.posKey(eq.op1.$1, eq.op1.$2));
      final v2 = _cellValue(PuzzleGrid.posKey(eq.op2.$1, eq.op2.$2));
      final vr = _cellValue(PuzzleGrid.posKey(eq.result.$1, eq.result.$2));
      if (v1 == null || v2 == null || vr == null) return false;
      final op = grid.operators[PuzzleGrid.posKey(eq.opCell.$1, eq.opCell.$2)]!;
      if (!_equationHolds(v1, op, v2, vr)) return false;
    }
    return true;
  }

  int? _cellValue(String key) {
    if (userInputs.containsKey(key)) return userInputs[key];
    if (grid.blankCells.contains(key)) return null;
    return grid.numberValues[key];
  }

  static bool _equationHolds(int op1, String operator, int op2, int result) {
    switch (operator) {
      case '+': return op1 + op2 == result;
      case '-': return op1 - op2 == result;
      case '\u00D7': return op1 * op2 == result;
      case '\u00F7': return op2 != 0 && op1 % op2 == 0 && op1 ~/ op2 == result;
      default: return false;
    }
  }

  PuzzleState copyWith({
    Map<String, int>? userInputs,
    String? selectedBlankKey,
    bool clearSelectedBlank = false,
    List<String>? inputHistory,
    List<int>? remainingBankValues,
    bool? hintUsed,
    int? elapsedSeconds,
    bool? timerStopped,
    bool? isComplete,
  }) {
    return PuzzleState(
      grid: grid,
      userInputs: userInputs ?? this.userInputs,
      selectedBlankKey: clearSelectedBlank ? null : (selectedBlankKey ?? this.selectedBlankKey),
      inputHistory: inputHistory ?? this.inputHistory,
      remainingBankValues: remainingBankValues ?? this.remainingBankValues,
      hintUsed: hintUsed ?? this.hintUsed,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      timerStopped: timerStopped ?? this.timerStopped,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}