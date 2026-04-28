// AdMob 광고 서비스: 전면(인터스티셜) 광고 로드·노출을 담당합니다. 배너는 BannerAdWidget에서 직접 로드합니다.
// 웹(Chrome)에서는 AdMob 미지원이므로 no-op 처리됩니다. (dart:io 미사용으로 웹 빌드 가능)

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob 전면 광고 로드·노출 (10레벨마다 노출)
class AdService extends GetxService {
  InterstitialAd? _interstitialAd;

  /// Android 테스트 전면 광고 ID. 출시 시 AdMob 콘솔에서 발급한 ID로 교체
  /// 웹이 아닐 때만 사용되며, 모바일에서는 Android 기준 사용 (iOS는 동일 테스트 ID 계열)
  static String get interstitialAdUnitId {
    return 'ca-app-pub-2850426593033777/9348660021';
  }

  /// 앱/게임 시작 후 전면 광고 1회 미리 로드. 웹에서는 아무 작업 안 함.
  Future<void> init() async {
    if (kIsWeb) return;
    await loadInterstitial();
  }

  /// 전면 광고 로드 (노출 후 다음 노출을 위해 다시 호출). 웹에서는 호출하지 않음.
  Future<void> loadInterstitial() async {
    if (kIsWeb) return;
    await InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _setFullScreenCallback(ad);
        },
        onAdFailedToLoad: (LoadAdError error) {
          if (kDebugMode) {
            print('AdMob Interstitial failed to load: $error');
          }
          _interstitialAd = null;
        },
      ),
    );
  }

  void _setFullScreenCallback(InterstitialAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        ad.dispose();
        _interstitialAd = null;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        ad.dispose();
        _interstitialAd = null;
      },
    );
  }

  /// 10레벨마다 전면 광고 노출. 레벨 클리어 직후 호출. 웹에서는 no-op.
  void showInterstitialEvery10Levels(int clearedLevel) {
    if (kIsWeb) return;
    if (clearedLevel <= 0 || clearedLevel % 10 != 0) return;
    if (_interstitialAd == null) return;
    _interstitialAd!.show();
    _interstitialAd = null;
  }
}
