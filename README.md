# Pikuman2 : Math Puzzle

산수 계산 퍼즐 게임 (Flutter · GetX · Android).  
스토어·UI 표기: **Pikuman2 : Math Puzzle** / 패키지명: `pikuman2_math_puzzle`

> ⚠️ 현재 코드베이스는 구 프로젝트(Pikuman Mahjong Puzzle)를 기반으로 하며,  
> 아래 작업 계획에 따라 **새 게임(산수 퍼즐)으로 전환 작업 중**임.

---

## 진행 상황 (최종 업데이트: 2026-04-28)

> 다음에 이어서 작업할 때는 이 섹션과 아래 "다음 할 일"을 먼저 확인한 뒤 진행할 것.

### [구 프로젝트] 완료된 작업 (Pikuman Mahjong Puzzle 기준)

- 프로젝트 초기화 및 Feature 기반 폴더 구조
- 앱 진입·라우트(GetX), 스플래시 → 게임 화면 이동
- 게임 로직, 레벨 설계(CSV), UI 전반, AdMob, 다국어, 스플래시 1·2, 100레벨 완료 화면
- 사운드(audioplayers 구조), 타일 레이어 3D 배치, 스킨 랜덤, 웹 대응
- **[2026-04-18]** 이관 점검 완료: `com.interpage.pikuman`으로 번들 식별자 통일, debug 빌드 성공 확인

### [신 프로젝트] 완료된 작업 (Pikuman2 Math Puzzle 전환 작업)

- **[2026-04-27] 1단계 완료**: 퍼즐 그리드 템플릿 설계 확정 및 승인 (아래 상세 내용 참고)
- **[2026-04-27] 2단계 완료**: 앱 기본 정보 수정
  - `pubspec.yaml`: name → `pikuman2_math_puzzle`, description 수정, `url_launcher` 패키지 추가
  - `AndroidManifest.xml`: android:label → `Pikuman2 : Math Puzzle`
- **[2026-04-27] 3단계 완료**: 게임 핵심 로직 신규 구현
  - `lib/features/game/logic/puzzle_templates.dart` (신규): S1·S2·M1·L1 템플릿 정의
  - `lib/features/game/logic/puzzle_generator.dart` (신규): 백트래킹 기반 숫자 생성 알고리즘 + PuzzleGrid 모델
  - `lib/features/game/logic/puzzle_state.dart` (신규): 게임 상태 모델 (PuzzleState, BlankCellStatus)
  - `lib/features/game/logic/level_design_loader.dart` (재작성): 새 CSV 형식(allowed_operations, number_blanks, number_range) 파싱
  - `lib/features/game/controllers/game_controller.dart` (재작성): 산수 퍼즐 전용 컨트롤러 (빈칸 선택, 숫자 입력, Back, Hint, 타이머, 클리어 판정)
  - `lib/core/constants/game_constants.dart` (수정): 새 상수 정의 (totalLevels=100, totalLevelsExtended=200)
  - `lib/core/services/level_progress_service.dart` (수정): 확장 모드(101~200레벨) 해금 기능 추가
- **[2026-04-27] 4단계 완료**: 게임 화면 UI 완전 재구현
  - `lib/features/game/presentation/game_page.dart` (재작성): 상단 바·타이머·클리어 오버레이
  - `lib/features/game/presentation/widgets/puzzle_grid_widget.dart` (신규): 퍼즐 그리드 렌더링 위젯
  - `lib/features/game/presentation/widgets/number_bank_widget.dart` (신규): 숫자 뱅크 + Back/Hint 버튼
  - 구 파일 삭제: `game_state.dart`, `game_rules.dart`, `level_data.dart`, `level_design.dart`, `models/tile_model.dart`, `models/level_model.dart`, `flying_tile_overlay.dart`, `tile_emojis.dart`
- **[2026-04-27] 5단계 완료**: 결과 화면 정리
  - `lib/features/completion/presentation/completion_page.dart` (재작성): 100레벨 완료(Try 버튼 포함) / 200레벨 완전 클리어 화면
  - `lib/app/routes/app_pages.dart` (수정): 사용하지 않는 `result` 라우트 상수 제거
- **[2026-04-27] 6단계 완료**: 설정 화면 업데이트
  - `lib/core/services/settings_service.dart` (수정): `musicEnabled` 키 추가
  - `lib/features/settings/controllers/settings_controller.dart` (수정): `musicEnabled` RxBool 추가, BGM 연동
  - `lib/features/settings/presentation/settings_page.dart` (재작성): BGM 토글·Rating 항목(별 5개 → Play Store) 추가
- **[2026-04-27] 7단계 완료**: 오디오 서비스 업데이트
  - `lib/core/services/audio_service.dart` (재작성): BGM 플레이어 추가, `playCellSelectSound()`, `playEquationCompleteSound()` 신규 메서드
- **[2026-04-27] 8단계 완료**: 전체 연결 및 점검
  - `lib/main.dart` (수정): 세로 모드 고정, `permanent: true` 추가
  - `lib/core/l10n/app_translations.dart` (재작성): 4개 언어 전면 업데이트 (hint/BGM/rating 등 새 키)
  - `lib/features/main/controllers/main_controller.dart` (수정): 확장 모드 isAllClear 로직 수정
  - `lib/features/main/presentation/main_page.dart` (수정): 확장 모드 레벨 표시 업데이트
  - `dart analyze lib` → **No issues found!** 확인
- **[2026-04-28] 버그 수정 1차** (실기기 테스트 후 발견):
  - **버그1 수정** (`puzzle_templates.dart`): S2·M1·L1 템플릿의 세로 수식 방향 오류 수정
    - 세로 방향 `kCellEq`(row1)↔`kCellOp`(row3) 위치가 뒤바뀌어 있어 '위=중간○아래'로 잘못 표시됨
    - 올바른 방향 '위○중간=아래'로 셀 타입 및 equation의 opCell/eqCell 위치 교체
  - **버그2 수정** (`puzzle_state.dart`, `game_controller.dart`): 숫자 뱅크 소비 로직 재설계
    - 기존: 뱅크 = 미입력 빈칸의 canonical 값 목록(동적 계산) → 입력값≠canonical값일 때 오동작
    - 수정: `remainingBankValues` 필드를 독립 상태로 추가, 레벨 시작 시 초기화
    - 사용자가 입력한 값(canonical 무관)을 뱅크에서 소비, Back 시 복원
    - 정답 판정: canonical 값 비교 → 수식 성립 여부(Approach B)로 변경
  - GitHub 커밋 완료 (commit: `d8e30cf`)
- **[2026-04-28] 미해결 버그**: 레벨 11 이상(M1 템플릿 첫 등장) 진입 시 로딩 스피너만 표시되고 게임 화면이 뜨지 않는 현상
  - 원인 추정: `PuzzleGenerator.generate(kTemplateM1, config)`가 2000회 재시도 후에도 null 반환
  - M1 템플릿은 다중 역산 제약(`_computeOp2` 중첩)이 있어 특정 연산자 조합에서 성공 확률이 매우 낮음
  - **수정 방향**: 역산 구간에서 성공 가능한 연산자만 미리 배정하는 방식으로 M1/L1 생성 로직 개선 필요

---

## 게임 규칙 확정 사항 (2026-04-27 기준)

### 기본 규칙
- 십자말풀이 형태의 가로·세로 사칙연산 수식 퍼즐
- 제한 시간 없음. 경과 시간만 표시
- 실패 개념 없음 (실패 화면 삭제)
- 0, 음수, 소수 사용 안 함
- 나눗셈은 나머지가 없는 경우만 생성

### 타이머
- 방식: 경과시간 (시작부터 계속 증가)
- 표시 형식: `MM:SS` (예: `03:45`)
- 최대: `99:59`. 초과 시 `00:00`으로 고정 후 타이머 정지

### 빈칸 입력 방식
- 빈칸을 먼저 선택(초록색 테두리 표시) → 하단 숫자 뱅크에서 숫자 선택 → 빈칸에 입력
- 입력된 값이 해당 라인 수식을 만족하면 파란색 테두리 표시
- 입력된 값이 틀리면 빨간색 테두리 표시
- 지정 답이 아니더라도 해당 라인 수식이 맞으면 맞다고 표시됨

### Back 버튼
- 직전에 입력한 숫자를 역순으로 취소하여 빈칸으로 복원
- 횟수 제한 없음

### Hint 버튼
- 매 판 1개만 사용 가능
- 아직 풀지 않은 빈칸 중 하나의 정답을 자동으로 입력해줌

### 레벨 표시
- 기본: `1/100` 형식 (1~100레벨 플레이 중)
- 101레벨 이상: `102/200` 형식 (분모가 200으로 변경)

---

## 화면별 구현 계획 (2026-04-27 확정)

| 화면 | 변경 여부 | 상세 내용 |
|------|-----------|-----------|
| 스플래시 1 | 유지 (나중에 이미지 교체) | interPAGE 로고, 파란 배경(#00B0F0) |
| 스플래시 2 | 유지 (나중에 이미지 교체) | pikuMAN 2 로고+캐릭터, 오렌지 배경(#ED7D31) |
| 메인 화면 | 거의 유지 (나중에 캐릭터 이미지만 교체) | 타이틀 "Pikuman2 : Math Puzzle", 현재 레벨 표시, Play 버튼, 설정 아이콘, 하단 배너 광고 |
| 게임 플레이 화면 | **완전 재구현** | 상단(홈/레벨/설정) 구조 재사용. 중앙 퍼즐 그리드 + 경과 타이머 신규 구현. 하단 숫자 뱅크 + Back/Hint 버튼 신규 구현. 배너 광고 유지 |
| 레벨 성공 화면 | 유지 | 초록 팝업, "축하합니다. Level Clear", Home / Next Level 버튼 |
| 레벨 실패 화면 | **삭제** | 이 게임은 실패 개념 없음 |
| 100레벨 완료 화면 | **수정** | 파란 팝업. 텍스트: "You finished Pikuman2. Challenge the next level?". Home 버튼(메인 이동) / Try 버튼(101레벨부터 200레벨 추가하여 계속). Try 선택 시 레벨 표시가 102/200 형식으로 변경됨 |
| 설정 화면 | **수정** | 기존 sound·vibration 토글 유지. **music 토글 추가(BGM on/off)**. Language 선택 유지(English 기본, 한국어/Español/日本語). **Rating 항목 추가(별 5개 UI, 누르면 플레이스토어 평가 페이지로 이동)**. 기존 설명 텍스트 제거하고 간결한 UI |

---

## 퍼즐 그리드 템플릿 설계 (1단계 완료·승인)

### 방식
- **템플릿 기반 + 숫자 랜덤 생성**
- 각 레벨 실행 시 해당 티어의 템플릿 중 랜덤 선택
- 선택된 템플릿 안에 CSV의 `allowed_operations`, `number_range` 기준으로 숫자 랜덤 생성 (제약 조건 만족 보장, 백트래킹 방식)
- CSV의 `number_blanks` 개수만큼 랜덤으로 빈칸 선택

### 기호 설명
- `□` = 숫자 칸 (프리필 또는 빈칸으로 사용)
- `○` = 연산자 (+, -, ×, ÷ 중 CSV allowed_operations 기준 랜덤 배정)
- `=` = 등호

### Tier S (소형, 레벨 1~10, 빈칸 1~5개, 총 9칸)

**S-1: 3줄 단순형** (H 수식 3개, 교차 없음)
```
□ ○ □ = □

□ ○ □ = □

□ ○ □ = □
```

**S-2: 프레임형** (H 2개 + V 2개, 코너 4개 교차점)
```
□ ○ □ = □
○        ○   ← 세로 연산자
□        □
=        =   ← 세로 등호
□ ○ □ = □
```
채움 예시: 6+4=10 / 9+3=12 / 세로: 6+3=9, 10+2=12 ✓

### Tier M (중형, 레벨 11~50, 빈칸 6~15개)

**M-1: 3열×2행 격자형** (H 3개 + V 6개, 15칸)
```
□ ○ □ = □
○    ○    ○   ← 세로 연산자
□    □    □
=    =    =   ← 세로 등호
□ ○ □ = □
○    ○    ○   ← 세로 연산자
□    □    □
=    =    =   ← 세로 등호
□ ○ □ = □
```

**M-2: 가로 확장형** (H 4개 + V 3개, 16칸) ← 미구현 (추후 추가 예정)
```
□ ○ □ = □ ○ □ = □
○         ○      ○
□         □      □
=         =      =
□ ○ □ = □ ○ □ = □
=         =      =
□         □      □
```

### Tier L (대형, 레벨 51~200, 빈칸 16~21개, 21칸)

**L-1: 5열×3행 격자형** (H 6개 + V 6개, 21칸)
```
□ ○ □ = □ ○ □ = □
○         ○      ○   ← 세로 연산자
□         □      □
=         =      =   ← 세로 등호
□ ○ □ = □ ○ □ = □
○         ○      ○   ← 세로 연산자
□         □      □
=         =      =   ← 세로 등호
□ ○ □ = □ ○ □ = □
```

### 레벨-티어 매핑

| 레벨 범위 | 빈칸 수 | 사용 티어 | 총 칸 수 | 남는 프리필 최소 |
|-----------|---------|-----------|---------|-----------------|
| 1~10 | 1~5 | S (9칸) | 9 | 4개 이상 |
| 11~50 | 6~15 | M (15~16칸) | 15~16 | 0~9개 |
| 51~200 | 16~21 | L (21칸) | 21 | 0~5개 |

> 고레벨(빈칸 많음)에서는 하단 숫자 뱅크 + 수식 구조를 조합해 추론하는 것이 핵심 게임플레이.  
> 각 티어당 최종 3개 변형 제공 예정 (M-3, S-3 등 추후 추가).

### 숫자 생성 알고리즘 핵심 규칙
- 0, 음수, 소수 결과 불가
- 나눗셈은 나머지 없는 경우만 허용
- 교차점(junction) 셀은 가로·세로 두 수식 모두에서 유효해야 함
- 제약 조건 불만족 시 백트래킹으로 재시도
- CSV의 `number_range` 범위 내 숫자만 사용

---

## 레벨 디자인 CSV

- **파일 경로**: `assets/data/level_design.csv`
- **컬럼**: `level`, `allowed_operations`, `number_blanks`, `number_range`
- **총 레벨**: 200 (1~100: 기본, 101~200: 100레벨 클리어 후 추가 도전)
- **원본 파일 위치**: `C:\Users\꺼삐딴리\내 드라이브\20_baal\03_pikuman2\level_design.csv`

난이도 구조:
- 레벨 1~5: `+` 만, 빈칸 1~3개, 숫자 1~9
- 레벨 6~10: `+-`, 빈칸 3~5개
- 레벨 11~15: `+-*`, 빈칸 6~8개
- 레벨 16~: `+-*/` 전체, 빈칸 8개~점진 증가
- 레벨 96~200: `+-*/`, 빈칸 20~21개, 숫자 1~99

---

## 오디오

- **BGM**: 이번 게임부터 다시 추가. 파일 추후 별도 전달 예정. 구조만 먼저 구현
- **효과음**: 빈칸 선택, 수식 1개 완성, 레벨 클리어, 100레벨 클리어 (파일 추후 전달)
- **진동**: 오답 입력 시 햅틱 (설정에서 on/off)

---

## 추후 별도 전달 예정 자산

- 스플래시 1·2 이미지 교체본
- 메인 화면 캐릭터 이미지 교체본
- BGM 파일 및 효과음 파일

---

## 다음 할 일

> **모든 계획 단계(1~8단계) 완료!** (2026-04-27)  
> 현재는 실기기 테스트 중 발견된 버그 수정 및 안정화 작업 진행 중.

- [x] **1단계**: 퍼즐 그리드 템플릿 설계 & 승인 ✅
- [x] **2단계**: 앱 기본 정보 수정 ✅
- [x] **3단계**: 게임 핵심 로직 구현 ✅
- [x] **4단계**: 게임 화면 UI 구현 ✅
- [x] **5단계**: 결과 화면 정리 ✅
- [x] **6단계**: 설정 화면 업데이트 ✅
- [x] **7단계**: 오디오 서비스 업데이트 ✅
- [x] **8단계**: 전체 연결 및 점검 ✅

## 🔥 즉시 해야 할 버그 수정

- [ ] **[우선순위 1] 레벨 11+ 로딩 불가 버그**
  - 증상: 레벨 11 이상 진입 시 로딩 스피너만 표시, 게임 화면 미표시
  - 원인: `PuzzleGenerator._fillM1()`의 다중 역산 제약으로 2000회 재시도 후 null 반환
  - 수정 방향: M1·L1 생성 시 역산(`_computeOp2`) 구간의 연산자를 성공 가능한 경우만 배정
  - 관련 파일: `lib/features/game/logic/puzzle_generator.dart`

## 추후 작업 (파일 수령 후 진행)

- [ ] 스플래시 1·2 이미지 교체본 적용
- [ ] 메인 화면 캐릭터 이미지 교체본 적용
- [ ] BGM 파일(`assets/sounds/bgm.mp3`) 추가 → AudioService 연결
- [ ] 효과음 파일 추가 (`cell_select.wav`, `equation_complete.wav`, `level_clear.mp3`, `100_level_clear.mp3`)
- [ ] AdMob 테스트 ID → 실제 광고 ID 교체 (출시 전)
- [ ] 전체 레벨(1~200) 실기기 테스트 및 추가 버그 수정
- [ ] Google Play Store 출시

---

## 4단계 시작 전 확인 사항

- `game_controller.dart`는 `AudioService`에 `playCellSelectSound()`, `playEquationCompleteSound()` 메서드가 있다고 가정함 → **7단계에서 추가 예정**, 4단계 작업 중 일시적 컴파일 오류 발생 가능
- `pubspec.yaml`에 `url_launcher: ^6.3.1` 추가됨 → `flutter pub get` 필요
- 구 파일들(`tile_emojis.dart` 등)은 4단계에서 `game_page.dart` 재작성 완료 후 삭제

---

## 실행 방법

```bash
flutter pub get
flutter run
```

(에뮬레이터 또는 Android 기기 연결 필요)

---

## 참고

- 프로젝트 규칙·기획: `.cursorrules`
- Flutter: [공식 문서](https://docs.flutter.dev/)
- 이관 체크리스트: `MIGRATION_CHECKLIST.md`
