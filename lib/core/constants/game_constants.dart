// 게임 전역 상수: 레벨 수, 경과 타이머 최대값 등 게임 규칙 상수를 정의합니다.

/// 게임에서 사용하는 전역 상수 모음
class GameConstants {
  GameConstants._();

  /// 기본 총 레벨 수 (1~100: 기본 플레이)
  static const int totalLevels = 100;

  /// 확장 총 레벨 수 (101~200: 100레벨 클리어 후 도전 가능)
  static const int totalLevelsExtended = 200;

  /// 경과 타이머 최대 표시값(초): 99분 59초 = 5999초
  /// 초과 시 00:00으로 표시 후 타이머 정지
  static const int maxElapsedSeconds = 5999;

  /// 힌트 사용 가능 횟수 (한 판에 1회)
  static const int maxHintsPerLevel = 1;

  /// 전면 광고 표시 주기 (10레벨마다)
  static const int interstitialAdInterval = 10;
}
