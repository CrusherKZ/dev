// lib/core/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/track.dart';
import '../models/playlist.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.10.14:3000';
  // For physical device use: 'http://YOUR_PC_IP:3000'
  
  final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiService() : _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        print('API Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }

  // Token management
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  // Auth endpoints
  Future<Map<String, dynamic>> register(String email, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'password': password,
      });
      
      final token = response.data['token'];
      await saveToken(token);
      
      return {
        'user': User.fromJson(response.data['user']),
        'token': token,
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      
      final token = response.data['token'];
      await saveToken(token);
      
      return {
        'user': User.fromJson(response.data['user']),
        'token': token,
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      return User.fromJson(response.data['user']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    await deleteToken();
  }

  // Tracks endpoints
  Future<List<Track>> getTracks() async {
    try {
      final response = await _dio.get('/tracks');
      return (response.data['tracks'] as List)
          .map((json) => Track.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Track> addTrack({
    required String title,
    String? artist,
    String? album,
    int? duration,
    required String fileUri,
  }) async {
    try {
      final response = await _dio.post('/tracks', data: {
        'title': title,
        'artist': artist,
        'album': album,
        'duration': duration,
        'fileUri': fileUri,
      });
      return Track.fromJson(response.data['track']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteTrack(int trackId) async {
    try {
      await _dio.delete('/tracks/$trackId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Playlists endpoints
  Future<List<Playlist>> getPlaylists() async {
    try {
      final response = await _dio.get('/playlists');
      return (response.data['playlists'] as List)
          .map((json) => Playlist.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Playlist> createPlaylist(String name) async {
    try {
      final response = await _dio.post('/playlists', data: {'name': name});
      return Playlist.fromJson(response.data['playlist']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPlaylistDetails(int playlistId) async {
    try {
      final response = await _dio.get('/playlists/$playlistId');
      return {
        'playlist': Playlist.fromJson(response.data['playlist']),
        'tracks': (response.data['tracks'] as List)
            .map((json) => Track.fromJson(json))
            .toList(),
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> addTrackToPlaylist(int playlistId, int trackId) async {
    try {
      await _dio.post('/playlists/$playlistId/tracks', data: {
        'trackId': trackId,
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> removeTrackFromPlaylist(int playlistId, int trackId) async {
    try {
      await _dio.delete('/playlists/$playlistId/tracks/$trackId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Playlist> updatePlaylist(int playlistId, String name) async {
    try {
      final response = await _dio.patch('/playlists/$playlistId', data: {
        'name': name,
      });
      return Playlist.fromJson(response.data['playlist']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deletePlaylist(int playlistId) async {
    try {
      await _dio.delete('/playlists/$playlistId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final error = e.response!.data['error'];
      return error ?? 'Server error';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Receive timeout';
    } else {
      return 'Network error: ${e.message}';
    }
  }
}