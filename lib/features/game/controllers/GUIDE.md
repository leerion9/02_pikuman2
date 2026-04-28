# game controllers

GetX 컨트롤러: 게임 화면의 상태와 사용자 액션을 처리합니다.

- **game_controller.dart**: 레벨 시작, 타일 탭(선택/매칭), Back(되살리기), Time stop, 타이머

로직(규칙·상태)은 logic/ 폴더의 순수 Dart를 사용하고, UI는 이 컨트롤러를 구독해 표시합니다.
