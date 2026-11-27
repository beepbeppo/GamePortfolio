import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  //separate background music and sound effects players
  static final AudioPlayer _bgmPlayer = AudioPlayer();
  static final AudioPlayer _sfxPlayer = AudioPlayer();
  

  static bool _initialized = false; //tracks if audio manager is initialized
  static bool musicEnabled = true; //tracks if music is enabled
  static bool sfxEnabled = true; //tracks if sound effects are enabled
  static bool _musicStarted = false;  //tracks if music has started

  static Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      // Set background music to loop infinitely
      _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      
      // Preload sound effects if necessary
      _initialized = true;
    } catch (e) {
      print('Error initializing audio: $e');
    }
  }

// Play background music if enabled as a loop
  static Future<void> playBackgroundMusic() async {
    if (!musicEnabled || !_initialized || _musicStarted) return;
    
    try {
      await _bgmPlayer.setVolume(0.3);
      await _bgmPlayer.play(AssetSource('audio/Crying_moaning_ambience_3.wav'));
      _musicStarted = true;
    } catch (e) {
      print('Error playing background music: $e');
    }
  }

//starts music on first user interaction
  static Future<void> tryStartMusic() async {
    if (!_musicStarted) {
      await playBackgroundMusic();
    }
  }
// Stop background music
  static Future<void> stopBackgroundMusic() async {
    await _bgmPlayer.stop();
    _musicStarted = false;
  }

// Pause and resume background music
  static Future<void> pauseBackgroundMusic() async {
    await _bgmPlayer.pause();
  }

  static Future<void> resumeBackgroundMusic() async {
    await _bgmPlayer.resume();
  }

// Play sound effects upon collisions or actions
  static Future<void> playHitEnemy() async {
    if (!sfxEnabled || !_initialized) return;
    
    // Try to start music on first sound effect if not already playing
    await tryStartMusic();
    
    try {
      await _sfxPlayer.play(
        AssetSource('audio/Breathing_fast.wav'),
        volume: 0.5,
      );
    } catch (e) {
      print('Error playing hit enemy sound: $e');
    }
  }

  static Future<void> playHitWall() async {
    if (!sfxEnabled || !_initialized) return;
    
    // Try to start music on first sound effect if not already playing
    await tryStartMusic();
    
    try {
      await _sfxPlayer.play(
        AssetSource('audio/Ghost_moan_2.wav'),
        volume: 0.4,
      );
    } catch (e) {
      print('Error playing hit wall sound: $e');
    }
  }

  static Future<void> playCollectSpirit() async {
    if (!sfxEnabled || !_initialized) return;
    
    // Try to start music on first sound effect if not alrady playing
    await tryStartMusic();
    
    try {
      await _sfxPlayer.play(
        AssetSource('audio/Swoosh_3.wav'),
        volume: 0.6,
      );
    } catch (e) {
      print('Error playing collect spirit sound: $e');
    }
  }

  static Future<void> playLevelComplete() async {
    if (!sfxEnabled || !_initialized) return;
    
    // Try to start music on first sound effect if not already playing
    await tryStartMusic();
    
    try {
      await _sfxPlayer.play(
        AssetSource('audio/yipee-45360.mp3'),
        volume: 0.7,
      );
    } catch (e) {
      print('Error playing level complete sound: $e');
    }
  }
//cleans up audio when game is closed
  static Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}