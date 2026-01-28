class Track {
  final int id;
  final String title;
  final String? artist;
  final String? album;
  final int? duration;
  final String fileUri;
  final DateTime createdAt;

  Track({
    required this.id,
    required this.title,
    this.artist,
    this.album,
    this.duration,
    required this.fileUri,
    required this.createdAt,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      album: json['album'],
      duration: json['duration'],
      fileUri: json['file_uri'] ?? json['fileUri'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'duration': duration,
      'fileUri': fileUri,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get displayName {
    if (artist != null && artist!.isNotEmpty) {
      return '$title - $artist';
    }
    return title;
  }

  String formatDuration() {
    if (duration == null) return '0:00';
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}