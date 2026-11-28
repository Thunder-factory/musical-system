import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/song_cover.dart';
import 'package:flutter_application_1/components/song_play_button.dart';
import 'package:flutter_application_1/components/song_status_badge.dart';
import 'package:flutter_application_1/models/community_models.dart';
import 'package:flutter_application_1/services/community_service.dart';

class CommunitySongCard extends StatefulWidget {
  final CommunitySongModel song;
  final bool isActive;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onLike;

  const CommunitySongCard({
    super.key,
    required this.song,
    required this.isActive,
    required this.isPlaying,
    required this.onPlay,
    required this.onLike,
  });

  @override
  State<CommunitySongCard> createState() => _CommunitySongCardState();
}

class _CommunitySongCardState extends State<CommunitySongCard> {
  String? _thumbnail;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    final url = widget.song.thumbnailUrl ??
        (widget.song.thumbnailS3Key == null
            ? null
            : await CommunityService.getThumbnailUrl(widget.song.id));
    if (mounted && url != null) {
      setState(() => _thumbnail = url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.isActive
              ? const Color(0xFFD97745)
              : const Color(0xFF243244),
        ),
      ),
      child: Row(
        children: [
          SongCover(
              imageUrl: _thumbnail,
              useAlbumCoverFallback: true,
              width: 64,
              height: 64,
              radius: 10),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                    song.userName.isEmpty
                        ? 'Usuario de la comunidad'
                        : song.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color(0xFF94A3B8), fontSize: 12)),
                const SizedBox(height: 7),
                Row(
                  children: [
                    if (song.tags.isNotEmpty)
                      Flexible(
                        child: Text(song.tags.take(2).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFFD97745), fontSize: 11)),
                      ),
                    const SizedBox(width: 8),
                    Icon(Icons.play_arrow, size: 13, color: Colors.grey[600]),
                    Text(_compact(song.playCount),
                        style:
                            TextStyle(color: Colors.grey[500], fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          if (widget.isActive) const SongStatusBadge(label: 'Activo'),
          const SizedBox(width: 4),
          IconButton(
            onPressed: widget.onLike,
            tooltip: song.isLiked ? 'Quitar me gusta' : 'Me gusta',
            icon: Icon(song.isLiked ? Icons.favorite : Icons.favorite_border,
                color:
                    song.isLiked ? Colors.redAccent : const Color(0xFF94A3B8),
                size: 20),
          ),
          SongPlayButton(
            onPressed: widget.onPlay,
            isPlaying: widget.isPlaying,
            backgroundColor: Colors.transparent,
            iconColor: widget.isActive ? const Color(0xFFD97745) : Colors.white,
          ),
        ],
      ),
    );
  }

  String _compact(int value) =>
      value >= 1000 ? '${(value / 1000).toStringAsFixed(1)}K' : '$value';
}
