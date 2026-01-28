// lib/screens/player/player_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/providers/music_provider.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({Key? key}) : super(key: key);

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
      ),
      body: Consumer<MusicProvider>(
        builder: (context, musicProvider, _) {
          final audioService = musicProvider.audioService;
          final currentTrack = audioService.currentTrack;

          if (currentTrack == null) {
            return const Center(
              child: Text('No track playing'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.music_note,
                          size: 100,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            Text(
                              currentTrack.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentTrack.artist ?? 'Unknown Artist',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    StreamBuilder<Duration?>(
                      stream: audioService.player.positionStream,
                      builder: (context, snapshot) {
                        final position = snapshot.data ?? Duration.zero;
                        final duration =
                            audioService.player.duration ?? Duration.zero;

                        return Column(
                          children: [
                            Slider(
                              value: position.inSeconds.toDouble(),
                              max: duration.inSeconds.toDouble(),
                              onChanged: (value) {
                                audioService.seek(Duration(seconds: value.toInt()));
                              },
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDuration(position)),
                                  Text(_formatDuration(duration)),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: Icon(
                            audioService.isShuffleEnabled
                                ? Icons.shuffle_on_rounded
                                : Icons.shuffle,
                            color: audioService.isShuffleEnabled
                                ? Colors.blue
                                : null,
                          ),
                          iconSize: 32,
                          onPressed: () {
                            audioService.toggleShuffle();
                            setState(() {});
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_previous),
                          iconSize: 48,
                          onPressed: audioService.skipToPrevious,
                        ),
                        StreamBuilder<PlayerState>(
                          stream: audioService.player.playerStateStream,
                          builder: (context, snapshot) {
                            final playerState = snapshot.data;
                            final playing = playerState?.playing ?? false;

                            return IconButton(
                              icon: Icon(
                                playing ? Icons.pause : Icons.play_arrow,
                              ),
                              iconSize: 64,
                              onPressed: audioService.togglePlayPause,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next),
                          iconSize: 48,
                          onPressed: audioService.skipToNext,
                        ),
                        IconButton(
                          icon: Icon(
                            audioService.loopMode == LoopMode.off
                                ? Icons.repeat
                                : audioService.loopMode == LoopMode.one
                                    ? Icons.repeat_one
                                    : Icons.repeat_on,
                            color: audioService.loopMode != LoopMode.off
                                ? Colors.blue
                                : null,
                          ),
                          iconSize: 32,
                          onPressed: () {
                            audioService.toggleRepeat();
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}