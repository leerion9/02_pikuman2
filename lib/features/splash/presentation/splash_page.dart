// 스플래시 화면 UI: 앱 최초 실행 시 잠깐 노출되는 화면입니다.
// 스플래시1: 회사 로고 (interpage) 노출
// 스플래시2: 게임 스플래시(splash2.png) 및 로딩 표시
// 그 후 메인(홈) 화면으로 이동합니다.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_pages.dart';

/// 스플래시 화면 (회사 로고 -> 게임 로고 및 로딩 -> 메인 화면)
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // 현재 스플래시 단계 (1: 회사 로고, 2: 게임 로고 및 로딩)
  int _splashStage = 1;

  @override
  void initState() {
    super.initState();
    _startSplashSequence();
  }

  void _startSplashSequence() async {
    // 1단계: 회사 로고 1.5초 표시
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    // 2단계: 게임 로고 및 로딩 화면으로 전환
    setState(() {
      _splashStage = 2;
    });

    // 2단계: 1.5초 유지 후 메인 화면으로 이동
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    
    Get.offNamed(AppRoutes.main);
  }

  /// 스플래시 1단계(s2): 회사 로고 화면 전체 배경색 — 상·하단까지 파란색으로 채움 (#00B0F0)
  static const Color _splash1Background = Color(0xFF00B0F0);
  /// 스플래시 2단계: splash2.png와 맞춘 배경색 (#F58220)
  static const Color _splash2Background = Color(0xFFF58220);

  @override
  Widget build(BuildContext context) {
    final bgColor = _splashStage == 1 ? _splash1Background : _splash2Background;
    return Scaffold(
      backgroundColor: bgColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: bgColor,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _splashStage == 1
              ? Center(child: _buildCompanyLogo())
              : _buildGameLogo(),
        ),
      ),
    );
  }

  /// 1단계(s2): 회사 로고 위젯 (inter PAGE) — 화면 전체가 파란색, 이미지는 중앙
  Widget _buildCompanyLogo() {
    return Image.asset(
      key: const ValueKey('company_logo'),
      'assets/splash/splash_1.png',
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
    );
  }

  /// 2단계: splash2.png를 화면에 채우고, 로딩은 이미지 위에 겹쳐 색 띠어짐 없음
  Widget _buildGameLogo() {
    return Stack(
      key: const ValueKey('game_logo'),
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/splash/splash2.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  'Loading...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.9),
                    shadows: const [
                      Shadow(
                        blurRadius: 8,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
