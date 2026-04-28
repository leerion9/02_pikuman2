# features 폴더

기능 단위(Feature-based)로 화면과 로직을 나눈 모듈들이 들어 있습니다.

각 하위 폴더는 하나의 기능(화면 흐름)을 담당합니다.

- **splash**: 스플래시 1·2 (회사 로고 → 게임 로고·로딩)
- **main**: 메인 화면
- **game**: 게임 플레이 화면 및 게임 로직
- **result**: 레벨 성공/실패 결과 화면
- **completion**: 100레벨 클리어 후 최종 완료 화면
- **settings**: 설정 화면

각 feature 안에서는 presentation(UI)과 controllers(로직)를 분리해 두세요.
