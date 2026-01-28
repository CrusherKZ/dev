import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/music_provider.dart';
import '../../core/models/track.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final int playlistId;

  const PlaylistDetailScreen({Key? key, required this.playlistId}) : super(key: key);

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  String _playlistName = '';
  List<Track> _tracks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaylist();
  }

  Future<void> _loadPlaylist() async {
    setState(() => _isLoading = true);

    final musicProvider = context.read<MusicProvider>();
    final data = await musicProvider.loadPlaylistDetails(widget.playlistId);

    if (data != null && mounted) {
      setState(() {
        _playlistName = data['playlist'].name;
        _tracks = data['tracks'];
        _isLoading = false;
      });
    }
  }

  void _playPlaylist() {
    if (_tracks.isNotEmpty) {
      context.read<MusicProvider>().playTracks(_tracks);
      Navigator.pushNamed(context, '/player');
    }
  }

  Future<void> _removeTrack(int trackId) async {
    final success = await context
        .read<MusicProvider>()
        .removeTrackFromPlaylist(widget.playlistId, trackId);

    if (success) {
      _loadPlaylist();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_playlistName),
        actions: [
          if (_tracks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: _playPlaylist,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tracks.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.music_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No tracks in this playlist'),
                      SizedBox(height: 8),
                      Text('Add tracks from your library',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _tracks.length,
                  itemBuilder: (context, index) {
                    final track = _tracks[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text('${index + 1}'),
                      ),
                      title: Text(track.title),
                      subtitle: Text(
                        track.artist ?? 'Unknown Artist',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: Colors.red),
                        onPressed: () => _removeTrack(track.id),
                      ),
                      onTap: () {
                        context
                            .read<MusicProvider>()
                            .playTracks(_tracks, startIndex: index);
                        Navigator.pushNamed(context, '/player');
                      },
                    );
                  },
                ),
    );
  }
}