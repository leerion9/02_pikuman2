// 앱 루트 위젯: GetMaterialApp 및 테마·라우트·다국어 설정을 담당하는 파일입니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import '../core/l10n/app_translations.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'appTitle'.tr,
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      translations: AppTranslations(),
      locale: Get.locale ?? const Locale('en'),
      fallbackLocale: const Locale('en'),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // TODO: 404 또는 미등록 라우트 시 보여줄 페이지 추가 시 unknownRoute 설정
    );
  }
}
