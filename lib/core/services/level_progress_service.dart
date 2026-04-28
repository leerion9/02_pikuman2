// 진행 레벨 저장 서비스: 다음에 플레이할 레벨과 확장 모드 해금 여부를 SharedPreferences에 저장합니다.

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/game_constants.dart';

/// 레벨 진행 상황(다음 플레이 레벨, 확장 모드)을 로컬에 저장하고 불러오는 서비스
class LevelProgressService {
  LevelProgressService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyNextPlayableLevel = 'next_playable_level';
  static const String _keyExtendedUnlocked = 'extended_mode_unlocked';

  /// 저장된 다음 플레이 가능 레벨을 반환합니다 (없으면 1).
  int getNextPlayableLevel() {
    return _prefs.getInt(_keyNextPlayableLevel) ?? 1;
  }

  /// 다음 플레이 가능 레벨을 저장합니다.
  /// 확장 모드 해금 여부에 따라 최대값이 달라집니다.
  Future<void> setNextPlayableLevel(int level) async {
    final maxLevel = isExtendedMode()
        ? GameConstants.totalLevelsExtended + 1
        : GameConstants.totalLevels + 1;
    final clamped = level.clamp(1, maxLevel);
    await _prefs.setInt(_keyNextPlayableLevel, clamped);
  }

  /// 확장 모드(101~200레벨) 해금 여부를 반환합니다.
  bool isExtendedMode() {
    return _prefs.getBool(_keyExtendedUnlocked) ?? false;
  }

  /// 확장 모드를 해금하고, 다음 플레이 레벨을 101로 설정합니다.
  Future<void> unlockExtendedMode() async {
    await _prefs.setBool(_keyExtendedUnlocked, true);
    await _prefs.setInt(_keyNextPlayableLevel, GameConstants.totalLevels + 1);
  }

  /// 진행 상황을 초기화합니다 (1레벨, 확장 모드 잠금).
  Future<void> reset() async {
    await _prefs.setInt(_keyNextPlayableLevel, 1);
    await _prefs.setBool(_keyExtendedUnlocked, false);
  }

  /// 현재 표시용 총 레벨 수를 반환합니다 (기본 100, 확장 시 200).
  int get displayTotalLevels => isExtendedMode()
      ? GameConstants.totalLevelsExtended
      : GameConstants.totalLevels;
}
