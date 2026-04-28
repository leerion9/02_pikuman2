// 하단 고정 배너 광고 위젯: AdMob 배너를 로드해 표시합니다. 메인·게임 화면 하단에 배치합니다.
// 웹(Chrome)에서는 AdMob 미지원이므로 placeholder만 표시합니다. (dart:io 미사용으로 웹 빌드 가능)

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// 화면 하단에 넣을 배너 광고 위젯 (로드 실패 시 빈 영역 유지)
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  /// 테스트 배너 ID. 출시 시 AdMob 콘솔에서 발급한 ID로 교체. 웹이 아닐 때만 사용.
  static String get _adUnitId => 'ca-app-pub-2850426593033777/7736195455';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAd());
  }

  Future<void> _loadAd() async {
    if (kIsWeb || !mounted) return;
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (!mounted) return;
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;

    final ad = BannerAd(
      adUnitId: _adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    );
    ad.load();
    if (mounted) setState(() => _bannerAd = ad);
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      return Container(
        height: 50,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: Text(
          'bannerAdPlaceholder'.tr,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
      );
    }
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
