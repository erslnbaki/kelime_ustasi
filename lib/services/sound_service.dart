import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = false;
  bool _musicPlaying = false;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;

  void updateSettings({required bool sound, required bool music}) {
    _soundEnabled = sound;

    if (music != _musicEnabled) {
      _musicEnabled = music;
      if (music) {
        playMusic();
      } else {
        stopMusic();
      }
    }
  }

  // ========== SES EFEKTLERİ ==========

  Future<void> playTap() async {
    await _playSfx('sounds/tap.ogg');
  }

  Future<void> playDelete() async {
    await _playSfx('sounds/delete.ogg');
  }

  Future<void> playFlip() async {
    await _playSfx('sounds/flip.ogg');
  }

  Future<void> playCorrect() async {
    await _playSfx('sounds/correct.ogg');
  }

  Future<void> playWrong() async {
    await _playSfx('sounds/wrong.ogg');
  }

  Future<void> playHint() async {
    await _playSfx('sounds/hint.ogg');
  }

  Future<void> playReward() async {
    await _playSfx('sounds/reward.ogg');
  }

  Future<void> _playSfx(String assetPath) async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Ses dosyası bulunamazsa sessizce devam et
    }
  }

  // ========== MÜZİK ==========

  Future<void> playMusic() async {
    if (!_musicEnabled || _musicPlaying) return;
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(0.3);
      await _musicPlayer.play(AssetSource('sounds/bg_music.mp3'));
      _musicPlaying = true;
    } catch (_) {
      // Müzik dosyası bulunamazsa sessizce devam et
    }
  }

  Future<void> stopMusic() async {
    try {
      await _musicPlayer.stop();
      _musicPlaying = false;
    } catch (_) {}
  }

  Future<void> pauseMusic() async {
    if (!_musicPlaying) return;
    try {
      await _musicPlayer.pause();
    } catch (_) {}
  }

  Future<void> resumeMusic() async {
    if (!_musicEnabled || !_musicPlaying) return;
    try {
      await _musicPlayer.resume();
    } catch (_) {}
  }

  void dispose() {
    _sfxPlayer.dispose();
    _musicPlayer.dispose();
  }
}
