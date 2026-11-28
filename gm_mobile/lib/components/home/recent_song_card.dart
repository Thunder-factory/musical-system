import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/song_cover.dart';
import 'package:flutter_application_1/components/song_play_button.dart';
import 'package:flutter_application_1/components/song_status_badge.dart';
import 'package:flutter_application_1/models/song.dart';
import 'package:flutter_application_1/services/song_service.dart';

class RecentSongCard extends StatefulWidget {
  final LibrarySong song;
  final VoidCallback onPlay;
  final bool isActive;
  final bool isPlaying;
  final bool isLoading;

  const RecentSongCard({
    super.key,
    required this.song,
    required this.onPlay,
    required this.isActive,
    required this.isPlaying,
    required this.isLoading,
  });

  @override
  State<RecentSongCard> createState() => _RecentSongCardState();
}

class _RecentSongCardState extends State<RecentSongCard> {
  String? _thumbnail;
  bool _useAlbumCover = false;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    final isExternal = widget.song.sourceType == 'uploaded' ||
        widget.song.audioS3Key?.startsWith('mix-exports/') == true;
    final url = isExternal
        ? null
        : widget.song.thumbnailUrl ??
            await SongService.getThumbnailUrl(widget.song.id);
    if (mounted && url != null) {
      setState(() => _thumbnail = url);
    } else if (mounted && isExternal) {
      setState(() => _useAlbumCover = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 154,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SongCover(
                  imageUrl: _thumbnail,
                  useAlbumCoverFallback: _useAlbumCover,
                  width: 154,
                  height: 154,
                  radius: 12),
              Positioned(
                right: 8,
                bottom: 8,
                child: SongPlayButton(
                    onPressed: widget.onPlay,
                    isPlaying: widget.isPlaying,
                    isLoading: widget.isLoading),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(widget.song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color:
                      widget.isActive ? const Color(0xFFD97745) : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Row(children: [
            Text(_dateLabel(widget.song.createdAt),
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
            if (widget.isActive) ...[
              const SizedBox(width: 6),
              const SongStatusBadge(label: 'Reproduciendo'),
            ],
          ]),
        ],
      ),
    );
  }

  String _dateLabel(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return 'Reciente';
    final today = DateTime.now();
    if (date.year == today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return 'Hoy';
    }
    return '${date.day}/${date.month}';
  }
}
