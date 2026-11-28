import 'package:flutter_application_1/models/community_models.dart';
import 'package:flutter_application_1/models/song.dart';

enum TrackSource { library, community }

class ActiveTrack {
  final String id;
  final String title;
  final String? subtitle;
  final String? thumbnailUrl;
  final String? url;
  final TrackSource source;

  const ActiveTrack({
    required this.id,
    required this.title,
    this.subtitle,
    this.thumbnailUrl,
    this.url,
    required this.source,
  });

  factory ActiveTrack.fromLibrary(LibrarySong song) => ActiveTrack(
        id: song.id,
        title: song.title,
        subtitle: song.genre,
        thumbnailUrl: song.thumbnailUrl,
        url: song.playUrl,
        source: TrackSource.library,
      );

  factory ActiveTrack.fromCommunity(CommunitySongModel song) => ActiveTrack(
        id: song.id,
        title: song.title,
        subtitle: song.tags.isNotEmpty ? song.tags.first : null,
        source: TrackSource.community,
      );
}

class GlobalPlayerState {
  final ActiveTrack? track;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;

  const GlobalPlayerState({
    this.track,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });
}
