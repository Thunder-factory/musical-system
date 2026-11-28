import 'package:flutter/material.dart';

import 'package:flutter_application_1/components/song_cover.dart';
import 'package:flutter_application_1/models/global_player_state.dart';

class GlobalMiniPlayer extends StatelessWidget {
  final GlobalPlayerState state;
  final VoidCallback onPlayPause;
  final VoidCallback onClose;

  const GlobalMiniPlayer({
    super.key,
    required this.state,
    required this.onPlayPause,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final track = state.track;
    if (track == null) return const SizedBox.shrink();
    final progress = state.duration.inMilliseconds > 0
        ? (state.position.inMilliseconds / state.duration.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    return Dismissible(
      key: ValueKey('mini-player-${track.id}'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => onClose(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          border: Border(top: BorderSide(color: Colors.grey[800]!)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[800],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFD97745),
                ),
                minHeight: 3,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SongCover(
                  imageUrl: track.thumbnailUrl,
                  width: 44,
                  height: 44,
                  radius: 8,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (track.subtitle != null)
                        Text(
                          track.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: state.isPlaying ? 'Pausar' : 'Reproducir',
                  onPressed: state.isLoading ? null : onPlayPause,
                  icon: state.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          state.isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill,
                          color: const Color(0xFFD97745),
                          size: 32,
                        ),
                ),
                IconButton(
                  tooltip: 'Cerrar reproductor',
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
