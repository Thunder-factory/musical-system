class KaraokePlayback {
  final String id;
  final String instrumentalUrl;
  final String? lyrics;
  final dynamic lyricsTimestamps;
  final String songId;
  final String title;
  final double duration;

  const KaraokePlayback({
    required this.id,
    required this.instrumentalUrl,
    this.lyrics,
    this.lyricsTimestamps,
    required this.songId,
    required this.title,
    required this.duration,
  });

  factory KaraokePlayback.fromJson(Map<String, dynamic> json) {
    final song = json['song'] is Map
        ? Map<String, dynamic>.from(json['song'] as Map)
        : <String, dynamic>{};
    final url = '${json['instrumental_url'] ?? ''}'.trim();
    if (url.isEmpty) {
      throw const FormatException('El Karaoke no tiene audio disponible');
    }
    return KaraokePlayback(
      id: '${json['id'] ?? ''}',
      instrumentalUrl: url,
      lyrics: json['lyrics'] as String?,
      lyricsTimestamps: json['lyrics_timestamps'],
      songId: '${song['id'] ?? ''}',
      title: '${song['title'] ?? 'Karaoke'}',
      duration: (song['duration'] as num?)?.toDouble() ?? 0,
    );
  }
}
