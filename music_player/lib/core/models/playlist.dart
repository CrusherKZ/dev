import 'track.dart';

class Playlist {
  final int id;
  final String name;
  final DateTime createdAt;
  List<Track>? tracks;

  Playlist({
    required this.id,
    required this.name,
    required this.createdAt,
    this.tracks,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'],
      name: json['name'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt']),
      tracks: json['tracks'] != null
          ? (json['tracks'] as List).map((t) => Track.fromJson(t)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      if (tracks != null) 'tracks': tracks!.map((t) => t.toJson()).toList(),
    };
  }
}