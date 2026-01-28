import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/providers/music_provider.dart';
import '../../core/models/track.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({Key? key}) : super(key: key);

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MusicProvider>().loadTracks();
    });
  }

  /// Запрос разрешений (Android 12 и ниже + Android 13+)
  Future<void> _requestPermissions() async {
    if (!Platform.isAndroid) return;

    // Android 13+ (READ_MEDIA_AUDIO)
    final audioStatus = await Permission.audio.request();
    if (audioStatus.isGranted) return;

    // Android 12 и ниже
    final storageStatus = await Permission.storage.request();
    if (!storageStatus.isGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Storage / Audio permission is required'),
        ),
      );
    }
  }

  Future<void> _pickFiles() async {
    await _requestPermissions();

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(

        type: FileType.audio,
        allowMultiple: true,
      );

      if (result == null) return;

      final musicProvider = context.read<MusicProvider>();

      for (final file in result.files) {
        if (file.path == null) continue;

        final title =
            file.name.replaceAll(RegExp(r'\.[^.]+$'), '');

        await musicProvider.addTrack(
          title: title,
          fileUri: file.path!,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${result.files.length} tracks added'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _playTrack(List<Track> tracks, int index) {
    context.read<MusicProvider>().playTracks(
          tracks,
          startIndex: index,
        );
    Navigator.pushNamed(context, '/player');
  }

  Future<void> _showAddToPlaylistDialog(Track track) async {
    final musicProvider = context.read<MusicProvider>();
    await musicProvider.loadPlaylists();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add to Playlist'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: musicProvider.playlists.length,
              itemBuilder: (context, index) {
                final playlist = musicProvider.playlists[index];
                return ListTile(
                  title: Text(playlist.name),
                  onTap: () async {
                    Navigator.pop(context);

                    final success =
                        await musicProvider.addTrackToPlaylist(
                      playlist.id,
                      track.id,
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Added to ${playlist.name}'
                                : 'Failed to add track',
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _pickFiles,
          ),
        ],
      ),
      body: Consumer<MusicProvider>(
        builder: (context, musicProvider, _) {
          if (musicProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (musicProvider.tracks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.music_off,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text('No tracks yet'),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _pickFiles,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Music'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => musicProvider.loadTracks(),
            child: ListView.builder(
              itemCount: musicProvider.tracks.length,
              itemBuilder: (context, index) {
                final track = musicProvider.tracks[index];

                return ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      track.title[0].toUpperCase(),
                    ),
                  ),
                  title: Text(track.title),
                  subtitle: Text(
                    track.artist ?? 'Unknown Artist',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'add_to_playlist') {
                        _showAddToPlaylistDialog(track);
                      } else if (value == 'delete') {
                        musicProvider.deleteTrack(track.id);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'add_to_playlist',
                        child: Row(
                          children: [
                            Icon(Icons.playlist_add),
                            SizedBox(width: 8),
                            Text('Add to Playlist'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  onTap: () =>
                      _playTrack(musicProvider.tracks, index),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
