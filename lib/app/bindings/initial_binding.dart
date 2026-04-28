// 앱 최초 실행 시 공통으로 주입할 바인딩을 정의하는 파일입니다.

import 'package:get/get.dart';

/// 앱 시작 시 한 번만 등록되는 전역 바인딩
/// 공통 서비스(저장소, 광고 등)를 여기서 주입할 수 있습니다.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: Get.put(StorageService()); 등 전역 의존성 추가
  }
}
