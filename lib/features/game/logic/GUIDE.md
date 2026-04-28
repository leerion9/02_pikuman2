# game logic

UI·GetX 없이 순수 Dart로만 게임 규칙을 구현한 폴더입니다.

- **game_rules.dart**: 선택 가능 여부(isTileSelectable), 매칭(doTilesMatch), 클리어 판정(isLevelComplete)
- **game_state.dart**: 한 판의 상태(제거된 타일, 선택된 타일, 남은 시간, 언도용 마지막 쌍 등)
- **level_data.dart**: 레벨별 고정 데이터(샘플 및 100레벨용)

화면·컨트롤러는 이 로직을 호출만 하고, 여기서는 Flutter를 import 하지 않습니다.
