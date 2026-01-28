// lib/core/services/audio_service.dart
import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../models/track.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  List<Track> _playlist = [];
  int _currentIndex = 0;
  bool _isShuffleEnabled = false;
  LoopMode _loopMode = LoopMode.off;

  AudioPlayer get player => _player;
  List<Track> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  bool get isShuffleEnabled => _isShuffleEnabled;
  LoopMode get loopMode => _loopMode;
  Track? get currentTrack => _playlist.isNotEmpty ? _playlist[_currentIndex] : null;

  AudioService() {
    _init();
  }

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        skipToNext();
      }
    });
  }

  Future<void> setPlaylist(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    
    _playlist = List.from(tracks);
    _currentIndex = startIndex;
    
    await _loadAndPlay(_playlist[_currentIndex]);
  }

  Future<void> _loadAndPlay(Track track) async {
    try {
      final file = File.fromUri(Uri.parse(track.fileUri));
      if (!await file.exists()) {
        print('File not found: ${track.fileUri}');
        return;
      }
      
      await _player.setFilePath(track.fileUri);
      await _player.play();
    } catch (e) {
      print('Error loading track: $e');
    }
  }

  Future<void> play() async {
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> skipToNext() async {
    if (_playlist.isEmpty) return;
    
    if (_isShuffleEnabled) {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
    } else {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
    }
    
    await _loadAndPlay(_playlist[_currentIndex]);
  }

  Future<void> skipToPrevious() async {
    if (_playlist.isEmpty) return;
    
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
    } else {
      _currentIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
      await _loadAndPlay(_playlist[_currentIndex]);
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    if (_isShuffleEnabled) {
      _playlist.shuffle();
    }
  }

  void toggleRepeat() {
    switch (_loopMode) {
      case LoopMode.off:
        _loopMode = LoopMode.all;
        _player.setLoopMode(LoopMode.all);
        break;
      case LoopMode.all:
        _loopMode = LoopMode.one;
        _player.setLoopMode(LoopMode.one);
        break;
      case LoopMode.one:
        _loopMode = LoopMode.off;
        _player.setLoopMode(LoopMode.off);
        break;
    }
  }

  void dispose() {
    _player.dispose();
  }
}