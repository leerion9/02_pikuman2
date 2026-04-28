// 오디오 서비스: BGM과 효과음(빈칸 선택·수식 완성·레벨 클리어·100레벨 클리어)을 재생합니다.

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'settings_service.dart';

/// BGM(배경 음악)과 효과음(SFX)을 담당하는 오디오 서비스
///
/// BGM 파일(sounds/bgm.mp3)은 추후 에셋에 추가 예정이므로,
/// 파일이 없을 경우 재생 오류를 조용히 무시합니다.
class AudioService extends GetxService {
  /// BGM 전용 플레이어 (루프 재생)
  late AudioPlayer _bgmPlayer;

  /// 효과음 전용 플레이어
  late AudioPlayer _sfxPlayer;

  /// BGM이 현재 재생 중인지 여부
  bool _isBgmPlaying = false;

  SettingsService get _settings => Get.find<SettingsService>();

  void _log(String message) {
    if (kDebugMode) debugPrint('[AudioService] $message');
  }

  @override
  void onInit() {
    super.onInit();
    _bgmPlayer = AudioPlayer(playerId: 'bgm_player');
    _sfxPlayer = AudioPlayer(playerId: 'sfx_player');
    // BGM은 루프 재생
    _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    // 앱 시작 시 BGM 재생 (설정에 따라)
    playBgm();
  }

  @override
  void onClose() {
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    super.onClose();
  }

  // ─────────────────────────── BGM ──────────────────────────────────────────

  /// BGM을 재생합니다. BGM 파일이 없으면 조용히 건너뜁니다.
  Future<void> playBgm() async {
    if (!_settings.musicEnabled) return;
    if (_isBgmPlaying) return;
    try {
      await _bgmPlayer.play(AssetSource('sounds/bgm.mp3'));
      _isBgmPlaying = true;
    } catch (e) {
      // BGM 파일 미등록 시 오류 무시 (추후 파일 추가 예정)
      _log('BGM 재생 실패 (파일 미등록 가능): $e');
    }
  }

  /// BGM을 일시 정지합니다.
  Future<void> pauseBgm() async {
    try {
      await _bgmPlayer.pause();
      _isBgmPlaying = false;
    } catch (e) {
      _log('BGM 일시정지 실패: $e');
    }
  }

  /// 일시 정지된 BGM을 다시 재생합니다.
  Future<void> resumeBgm() async {
    if (!_settings.musicEnabled) return;
    try {
      await _bgmPlayer.resume();
      _isBgmPlaying = true;
    } catch (e) {
      // resume 실패 시 처음부터 재생 시도
      await playBgm();
    }
  }

  /// BGM을 완전히 정지하고 처음으로 되돌립니다.
  Future<void> stopBgm() async {
    try {
      await _bgmPlayer.stop();
      _isBgmPlaying = false;
    } catch (e) {
      _log('BGM 정지 실패: $e');
    }
  }

  // ─────────────────────────── 효과음 ───────────────────────────────────────

  /// 효과음 에셋 파일을 재생합니다. 설정이 꺼져 있거나 파일 없으면 건너뜁니다.
  Future<void> _playSfx(String assetPath) async {
    if (!_settings.sfxEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (e) {
      _log('효과음 재생 실패 ($assetPath): $e');
    }
  }

  /// 빈칸 셀을 선택하거나 숫자를 입력할 때 효과음
  Future<void> playCellSelectSound() async {
    await _playSfx('sounds/cell_select.wav');
  }

  /// 하나의 수식(가로 또는 세로)이 완성됐을 때 효과음
  Future<void> playEquationCompleteSound() async {
    await _playSfx('sounds/equation_complete.wav');
  }

  /// 레벨 클리어(일반) 시 효과음
  Future<void> playLevelClearSound() async {
    await _playSfx('sounds/level_clear.mp3');
  }

  /// 100레벨(또는 200레벨) 전체 완료 시 효과음
  Future<void> playAllClearSound() async {
    await _playSfx('sounds/100_level_clear.mp3');
  }
}
