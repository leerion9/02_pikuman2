// 산수 퍼즐 게임 컨트롤러: 빈칸 선택·숫자 입력·Back·Hint·타이머·레벨 클리어를 담당합니다.

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';
import '../../../core/constants/game_constants.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/level_progress_service.dart';
import '../../../core/services/settings_service.dart';
import '../logic/level_design_loader.dart';
import '../logic/puzzle_generator.dart';
import '../logic/puzzle_state.dart';
import '../logic/puzzle_templates.dart';

/// 산수 퍼즐 게임 플레이 화면의 상태와 사용자 액션을 처리하는 컨트롤러
class GameController extends GetxController {
  GameController({required this.initialLevel});

  /// 게임 시작 레벨 번호
  final int initialLevel;

  /// 현재 퍼즐 게임 상태 (null이면 로딩 중)
  final state = Rx<PuzzleState?>(null);

  /// 레벨 클리어 오버레이 표시 여부
  final showClearOverlay = false.obs;

  /// 현재 플레이 중인 레벨 번호
  final currentLevel = 0.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    startLevel(initialLevel);
  }

  // ─────────────────────────── 레벨 시작 ────────────────────────────────────

  /// 새 레벨을 시작합니다. 퍼즐을 생성하고 타이머를 초기화합니다.
  void startLevel(int level) {
    _timer?.cancel();
    showClearOverlay.value = false;
    currentLevel.value = level;

    final config = getLevelConfig(level);
    if (config == null) return; // CSV에 해당 레벨 없음

    final template = _pickTemplate(level);
    final grid = PuzzleGenerator().generate(template, config);
    if (grid == null) return; // 생성 실패 (매우 드문 경우)

    // 뱅크 초기값: 모든 빈칸의 정답값을 정렬한 목록
    final initialBank = grid.blankCells
        .map((k) => grid.numberValues[k]!)
        .toList()
      ..sort();

    state.value = PuzzleState(
      grid: grid,
      userInputs: {},
      inputHistory: [],
      remainingBankValues: initialBank,
    );

    _startTimer();
  }

  /// 레벨에 맞는 템플릿을 선택합니다 (티어별 랜덤).
  PuzzleTemplate _pickTemplate(int level) {
    final rand = Random();
    if (level <= 10) {
      // Tier S: S1 또는 S2 랜덤 선택
      return rand.nextBool() ? kTemplateS1 : kTemplateS2;
    } else if (level <= 50) {
      // Tier M: M1
      return kTemplateM1;
    } else {
      // Tier L: L1
      return kTemplateL1;
    }
  }

  // ─────────────────────────── 타이머 ───────────────────────────────────────

  /// 경과 타이머를 시작합니다. 1초마다 elapsedSeconds를 증가시킵니다.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = state.value;
      if (s == null || s.timerStopped) return;

      final next = s.elapsedSeconds + 1;
      if (next > GameConstants.maxElapsedSeconds) {
        // 99:59 초과: 00:00 표시 후 타이머 정지
        state.value = s.copyWith(
          elapsedSeconds: GameConstants.maxElapsedSeconds + 1,
          timerStopped: true,
        );
      } else {
        state.value = s.copyWith(elapsedSeconds: next);
      }
    });
  }

  // ─────────────────────────── 사용자 액션 ──────────────────────────────────

  /// 빈칸 셀을 탭했을 때: 해당 빈칸을 선택 또는 선택 해제합니다.
  void onBlankTapped(String cellKey) {
    final s = state.value;
    if (s == null || s.isComplete) return;
    if (!s.grid.blankCells.contains(cellKey)) return;

    if (s.selectedBlankKey == cellKey) {
      // 이미 선택된 빈칸을 다시 탭하면 선택 해제
      state.value = s.copyWith(clearSelectedBlank: true);
    } else {
      state.value = s.copyWith(selectedBlankKey: cellKey);
    }
  }

  /// 숫자 뱅크에서 숫자를 선택했을 때: 선택된 빈칸에 해당 숫자를 입력합니다.
  void onNumberSelected(int value) {
    final s = state.value;
    if (s == null || s.isComplete) return;

    final selected = s.selectedBlankKey;
    if (selected == null) return; // 빈칸이 선택되지 않은 경우

    // 이미 채워진 빈칸이면 Back으로 지워야 재입력 가능
    if (s.userInputs.containsKey(selected)) return;

    // 뱅크에 해당 값이 남아있는지 확인 (입력된 값과 canonical 값 무관하게 뱅크 소비)
    if (!s.remainingBankValues.contains(value)) return;

    // 뱅크에서 해당 값 1개 제거
    final newBank = List<int>.from(s.remainingBankValues)..remove(value);

    final newInputs = Map<String, int>.from(s.userInputs)..[selected] = value;
    final newHistory = [...s.inputHistory, selected];

    var newState = s.copyWith(
      userInputs: newInputs,
      inputHistory: newHistory,
      remainingBankValues: newBank,
      clearSelectedBlank: true,
    );

    // 오답 입력 시 진동 피드백
    final newStatus = newState.getBlankStatus(selected);
    if (newStatus == BlankCellStatus.wrong) {
      triggerWrongInputFeedback();
    }

    // 효과음 재생
    _playSoundForInput(newState, selected);

    // 레벨 완료 체크
    if (newState.checkComplete()) {
      newState = newState.copyWith(isComplete: true, timerStopped: true);
      state.value = newState;
      _onLevelClear();
      return;
    }

    state.value = newState;
  }

  /// 직전에 입력한 숫자를 취소하고 빈칸으로 되돌립니다 (횟수 제한 없음).
  void undoLastInput() {
    final s = state.value;
    if (s == null || s.inputHistory.isEmpty || s.isComplete) return;

    final lastKey = s.inputHistory.last;
    final restoredValue = s.userInputs[lastKey]!; // 뱅크에 돌려줄 값

    final newInputs = Map<String, int>.from(s.userInputs)..remove(lastKey);
    final newHistory = s.inputHistory.sublist(0, s.inputHistory.length - 1);
    // 사용자가 입력했던 값을 뱅크에 복원 (정렬 유지)
    final newBank = [...s.remainingBankValues, restoredValue]..sort();

    state.value = s.copyWith(
      userInputs: newInputs,
      inputHistory: newHistory,
      remainingBankValues: newBank,
    );
  }

  /// 힌트 버튼: 아직 풀지 않은 빈칸 중 하나에 정답을 자동으로 입력합니다 (한 판 1회).
  void useHint() {
    final s = state.value;
    if (s == null || s.hintUsed || s.isComplete) return;

    final unfilled = s.grid.blankCells
        .where((k) => !s.userInputs.containsKey(k))
        .toList()
      ..shuffle();
    if (unfilled.isEmpty) return;

    final targetKey = unfilled.first;
    final hintValue = s.grid.numberValues[targetKey]!; // 힌트는 항상 canonical 정답 사용

    // 뱅크에서 힌트 값 제거
    final newBank = List<int>.from(s.remainingBankValues)..remove(hintValue);

    final newInputs = Map<String, int>.from(s.userInputs)..[targetKey] = hintValue;
    final newHistory = [...s.inputHistory, targetKey];

    var newState = s.copyWith(
      userInputs: newInputs,
      inputHistory: newHistory,
      remainingBankValues: newBank,
      hintUsed: true,
      clearSelectedBlank: true,
    );

    if (newState.checkComplete()) {
      newState = newState.copyWith(isComplete: true, timerStopped: true);
      state.value = newState;
      _onLevelClear();
      return;
    }

    state.value = newState;
  }

  // ─────────────────────────── 화면 이동 ────────────────────────────────────

  /// 홈(메인) 화면으로 이동합니다.
  void goHome() {
    _timer?.cancel();
    Get.offAllNamed(AppRoutes.main);
  }

  /// 클리어 오버레이에서 다음 레벨로 이동합니다.
  void goNextLevel() {
    showClearOverlay.value = false;
    startLevel(currentLevel.value + 1);
  }

  // ─────────────────────────── 레벨 클리어 처리 ─────────────────────────────

  /// 레벨을 클리어했을 때의 처리를 수행합니다.
  void _onLevelClear() {
    _timer?.cancel();
    final level = currentLevel.value;

    // 진행 레벨 저장
    try {
      final progressService = Get.find<LevelProgressService>();
      progressService.setNextPlayableLevel(level + 1);
    } catch (_) {}

    // 전면 광고 표시 (10레벨마다)
    try {
      if (Get.isRegistered<AdService>()) {
        Get.find<AdService>().showInterstitialEvery10Levels(level);
      }
    } catch (_) {}

    // 효과음 재생
    _playLevelClearSound(level);

    // 100레벨 또는 200레벨 완료 → 완료 화면으로 이동
    if (level == GameConstants.totalLevels) {
      Get.offAllNamed(AppRoutes.completion, arguments: false);
      return;
    }
    if (level == GameConstants.totalLevelsExtended) {
      Get.offAllNamed(AppRoutes.completion, arguments: true);
      return;
    }

    // 일반 레벨 클리어 → 오버레이 표시
    showClearOverlay.value = true;
  }

  // ─────────────────────────── 효과음 ───────────────────────────────────────

  /// 빈칸 입력 시 상태에 맞는 효과음을 재생합니다.
  void _playSoundForInput(PuzzleState s, String cellKey) {
    if (!Get.isRegistered<AudioService>()) return;
    final audio = Get.find<AudioService>();
    final status = s.getBlankStatus(cellKey);
    if (status == BlankCellStatus.correct) {
      audio.playEquationCompleteSound();
    } else {
      audio.playCellSelectSound();
    }
  }

  /// 오답 입력 시 햅틱 진동을 발생시킵니다.
  void triggerWrongInputFeedback() {
    try {
      final settings = Get.find<SettingsService>();
      if (settings.vibrationEnabled) {
        HapticFeedback.mediumImpact();
      }
    } catch (_) {}
  }

  void _playLevelClearSound(int level) {
    if (!Get.isRegistered<AudioService>()) return;
    final audio = Get.find<AudioService>();
    if (level >= GameConstants.totalLevels) {
      audio.playAllClearSound();
    } else {
      audio.playLevelClearSound();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
