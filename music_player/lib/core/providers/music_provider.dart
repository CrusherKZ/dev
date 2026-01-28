import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/audio_service.dart';
import '../models/track.dart';
import '../models/playlist.dart';

class MusicProvider with ChangeNotifier {
  final ApiService _apiService;
  final AudioService _audioService;

  List<Track> _tracks = [];
  List<Playlist> _playlists = [];
  bool _isLoading = false;
  String? _error;

  MusicProvider(this._apiService, this._audioService);

  List<Track> get tracks => _tracks;
  List<Playlist> get playlists => _playlists;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AudioService get audioService => _audioService;

  Future<void> loadTracks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tracks = await _apiService.getTracks();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTrack({
    required String title,
    String? artist,
    String? album,
    int? duration,
    required String fileUri,
  }) async {
    try {
      final track = await _apiService.addTrack(
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        fileUri: fileUri,
      );
      _tracks.insert(0, track);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteTrack(int trackId) async {
    try {
      await _apiService.deleteTrack(trackId);
      _tracks.removeWhere((t) => t.id == trackId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadPlaylists() async {
    _isLoading = true;
    notifyListeners();

    try {
      _playlists = await _apiService.getPlaylists();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createPlaylist(String name) async {
    try {
      final playlist = await _apiService.createPlaylist(name);
      _playlists.insert(0, playlist);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> loadPlaylistDetails(int playlistId) async {
    try {
      return await _apiService.getPlaylistDetails(playlistId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> addTrackToPlaylist(int playlistId, int trackId) async {
    try {
      await _apiService.addTrackToPlaylist(playlistId, trackId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeTrackFromPlaylist(int playlistId, int trackId) async {
    try {
      await _apiService.removeTrackFromPlaylist(playlistId, trackId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePlaylist(int playlistId, String name) async {
    try {
      final playlist = await _apiService.updatePlaylist(playlistId, name);
      final index = _playlists.indexWhere((p) => p.id == playlistId);
      if (index != -1) {
        _playlists[index] = playlist;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> deletePlaylist(int playlistId) async {
    try {
      await _apiService.deletePlaylist(playlistId);
      _playlists.removeWhere((p) => p.id == playlistId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void playTracks(List<Track> tracksToPlay, {int startIndex = 0}) {
    _audioService.setPlaylist(tracksToPlay, startIndex: startIndex);
    notifyListeners();
  }
}