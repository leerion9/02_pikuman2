// 다국어(영·한·스페인어·일본어) 문자열 맵. GetX translations로 사용합니다.

import 'package:get/get.dart';

/// 앱 전체 번역 키-문자열 맵 (기본: 영어)
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': _en,
        'ko': _ko,
        'es': _es,
        'ja': _ja,
      };

  // ─────────────────────────── 영어 ─────────────────────────────────────────
  static const Map<String, String> _en = {
    // 앱 공통
    'appTitle': 'Pikuman2 : Math Puzzle',
    'home': 'Home',
    'play': 'Play',
    'playAgain': 'Play Again',

    // 게임 화면
    'levelProgress': 'Level @current / @total',
    'currentLevel': 'Level @current / @total',
    'congrats': 'Congratulations!',
    'levelClear': 'Level Clear!',
    'nextLevel': 'Next Level',
    'backButton': 'Back',
    'hint': 'Hint',
    'hintUsed': 'Hint (Used)',

    // 완료 화면 (100레벨)
    'completion100Title': 'You finished Pikuman2!',
    'completion100Message': 'Challenge the next level?',
    'completionTryButton': 'Try',

    // 완료 화면 (200레벨)
    'completion200Title': 'All Clear!',
    'completion200Message':
        'Amazing! You\'ve completed all 200 levels!\nThank you for playing.',

    // 설정 화면
    'settingsTitle': 'Settings',
    'sectionSound': 'SOUND',
    'sfxTitle': 'Sound Effects',
    'bgmTitle': 'Background Music',
    'sectionVibration': 'VIBRATION',
    'vibrationTitle': 'Vibration (Haptic)',
    'sectionLanguage': 'LANGUAGE',
    'sectionRating': 'RATING',
    'ratingTitle': 'Rate this app',
    'languageNameEn': 'English',
    'languageNameKo': '한국어',
    'languageNameEs': 'Español',
    'languageNameJa': '日本語',

    // 메인 화면
    'allLevelsClear': 'All Levels Clear!',
    'bannerAdPlaceholder': 'Banner Ad',
  };

  // ─────────────────────────── 한국어 ───────────────────────────────────────
  static const Map<String, String> _ko = {
    'appTitle': 'Pikuman2 : Math Puzzle',
    'home': '홈',
    'play': '플레이',
    'playAgain': '다시 하기',

    'levelProgress': '레벨 @current / @total',
    'currentLevel': '레벨 @current / @total',
    'congrats': '축하합니다!',
    'levelClear': '레벨 클리어!',
    'nextLevel': '다음 레벨',
    'backButton': '되돌리기',
    'hint': '힌트',
    'hintUsed': '힌트 (사용됨)',

    'completion100Title': 'Pikuman2를 클리어했습니다!',
    'completion100Message': '다음 레벨에 도전하시겠습니까?',
    'completionTryButton': '도전',

    'completion200Title': '전체 클리어!',
    'completion200Message': '대단합니다! 200레벨을 모두 완료했습니다!\n플레이해 주셔서 감사합니다.',

    'settingsTitle': '설정',
    'sectionSound': '사운드',
    'sfxTitle': '효과음',
    'bgmTitle': '배경 음악',
    'sectionVibration': '진동',
    'vibrationTitle': '진동 (햅틱)',
    'sectionLanguage': '언어',
    'sectionRating': '평가',
    'ratingTitle': '앱 평가하기',
    'languageNameEn': 'English',
    'languageNameKo': '한국어',
    'languageNameEs': 'Español',
    'languageNameJa': '日本語',

    'allLevelsClear': '모든 레벨 클리어!',
    'bannerAdPlaceholder': '배너 광고 영역',
  };

  // ─────────────────────────── 스페인어 ─────────────────────────────────────
  static const Map<String, String> _es = {
    'appTitle': 'Pikuman2 : Math Puzzle',
    'home': 'Inicio',
    'play': 'Jugar',
    'playAgain': 'Jugar de nuevo',

    'levelProgress': 'Nivel @current / @total',
    'currentLevel': 'Nivel @current / @total',
    'congrats': '¡Felicidades!',
    'levelClear': '¡Nivel completado!',
    'nextLevel': 'Siguiente nivel',
    'backButton': 'Deshacer',
    'hint': 'Pista',
    'hintUsed': 'Pista (usada)',

    'completion100Title': '¡Completaste Pikuman2!',
    'completion100Message': '¿Quieres seguir con el siguiente nivel?',
    'completionTryButton': 'Intentar',

    'completion200Title': '¡Todo completado!',
    'completion200Message':
        '¡Increíble! Has completado los 200 niveles.\nGracias por jugar.',

    'settingsTitle': 'Ajustes',
    'sectionSound': 'SONIDO',
    'sfxTitle': 'Efectos de sonido',
    'bgmTitle': 'Música de fondo',
    'sectionVibration': 'VIBRACIÓN',
    'vibrationTitle': 'Vibración (táctil)',
    'sectionLanguage': 'IDIOMA',
    'sectionRating': 'VALORACIÓN',
    'ratingTitle': 'Valorar esta app',
    'languageNameEn': 'English',
    'languageNameKo': '한국어',
    'languageNameEs': 'Español',
    'languageNameJa': '日本語',

    'allLevelsClear': '¡Todos los niveles completados!',
    'bannerAdPlaceholder': 'Anuncio banner',
  };

  // ─────────────────────────── 일본어 ───────────────────────────────────────
  static const Map<String, String> _ja = {
    'appTitle': 'Pikuman2 : Math Puzzle',
    'home': 'ホーム',
    'play': 'プレイ',
    'playAgain': 'もう一度プレイ',

    'levelProgress': 'レベル @current / @total',
    'currentLevel': 'レベル @current / @total',
    'congrats': 'おめでとうございます！',
    'levelClear': 'レベルクリア！',
    'nextLevel': '次のレベル',
    'backButton': '元に戻す',
    'hint': 'ヒント',
    'hintUsed': 'ヒント（使用済み）',

    'completion100Title': 'Pikuman2をクリアしました！',
    'completion100Message': '次のレベルに挑戦しますか？',
    'completionTryButton': '挑戦',

    'completion200Title': '全クリア！',
    'completion200Message': 'すごい！200レベルをすべてクリアしました！\nプレイしてくれてありがとう。',

    'settingsTitle': '設定',
    'sectionSound': 'サウンド',
    'sfxTitle': '効果音',
    'bgmTitle': 'BGM',
    'sectionVibration': '振動',
    'vibrationTitle': '振動（ハプティック）',
    'sectionLanguage': '言語',
    'sectionRating': '評価',
    'ratingTitle': 'このアプリを評価する',
    'languageNameEn': 'English',
    'languageNameKo': '한국어',
    'languageNameEs': 'Español',
    'languageNameJa': '日本語',

    'allLevelsClear': '全レベルクリア！',
    'bannerAdPlaceholder': 'バナー広告',
  };
}
