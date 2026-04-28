# pikuman2 이관 체크리스트 (picman → pikuman2)

이 프로젝트는 `C:\cursor\01_picman`을 기반으로 `C:\cursor\02_pikuman2`로 **대부분 그대로 복사**해 시작합니다.  
단, **새 앱(기존 앱 업데이트 아님)** 이므로 스토어/빌드/외부연동에서 “식별자 충돌”이 나기 쉬운 항목들을 아래처럼 분리/점검합니다.

---

## 1) 복사 과정에서 제외(또는 주의)한 민감/식별자 파일

아래 파일들은 **실수로 포함되면 위험**할 수 있어 복사에서 제외 대상으로 잡았습니다.

- `android/key.properties` (서명키 경로/비밀번호가 들어갈 수 있음)
- `*.jks`, `*.keystore` (키스토어 파일)
- `google-services.json` (Firebase Android 설정)
- `GoogleService-Info.plist` (Firebase iOS 설정)

참고: 원본(`01_picman`)에는 위 실파일이 거의 없고, `android/key.properties.example`만 확인되었습니다.

---

## 2) “새 앱”으로 출시하기 위해 **반드시 분리/확인**할 항목 (사고 방지 1순위)

### A. 앱 ID (패키지/번들 식별자)

- **Android**
  - `android/app/build.gradle.kts`의 `applicationId`, `namespace` 확인
  - 기존 앱(`picman`)과 **완전히 다른 값**이어야 함
- **iOS**
  - Xcode 설정(또는 `ios/Runner.xcodeproj` 관련 설정)의 **Bundle Identifier** 확인
  - 기존 앱과 **완전히 다른 값**이어야 함

### B. 서명키/키스토어 정책

- **선택**
  - 기존 앱과 **같은 업로드 키**를 계속 쓸지
  - pikuman2 전용으로 **새 키**를 만들지
- 적용 위치
  - `android/key.properties` (실파일은 보통 로컬에서만 관리)
  - `android/app/build.gradle.kts` 서명 설정

### C. Firebase/AdMob/Analytics 등 외부 연동

기존 값이 남아있으면 “기존 앱 데이터”로 섞일 수 있습니다.

- **Firebase**
  - Android: `google-services.json` (새 앱용으로 재발급)
  - iOS: `GoogleService-Info.plist` (새 앱용으로 재발급)
- **AdMob**
  - 새 앱용 **AdMob App ID / 광고 단위 ID** 발급 후 코드 반영
- **Analytics/Crashlytics**
  - 사용한다면 새 앱으로 분리된 프로젝트/앱 설정 필요

---

## 3) 복사 후 빠르게 정상 동작 확인 (권장 순서)

- `flutter clean`
- `flutter pub get`
- `flutter run` (Android)
- (릴리즈 전) `flutter build appbundle --release`

---

## 3-1) (완료) 02_pikuman2 이관 점검 로그

- **[2026-04-18] Android**
  - `applicationId/namespace`: `com.interpage.pikuman` 확인
  - `android/key.properties` 없이도 **debug 빌드/실행 가능**하도록 조정(릴리즈 빌드에서만 필수)
  - `flutter build apk --debug` 성공 확인
- **[2026-04-18] iOS/macOS**
  - `com.example.picmanMahjong` 잔존값 제거
  - 번들 식별자 `com.interpage.pikuman`으로 통일

---

## 4) 다음 대화에서 같이 정리할 것(요청사항 큐)

- “pikuman2: math puzzle”에 맞게
  - 앱 표시명(런처에 보이는 이름), 상단 타이틀 텍스트, 테마 색상
  - 스플래시/아이콘(필요 시)

