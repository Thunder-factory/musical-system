import 'package:flutter_application_1/models/karaoke_status.dart';

class KaraokeCatalogSong {
  final String songId;
  final String title;
  final double duration;
  final String? thumbnailUrl;
  final bool hasLyrics;
  final String? karaokeStatus;

  const KaraokeCatalogSong({
    required this.songId,
    required this.title,
    required this.duration,
    this.thumbnailUrl,
    required this.hasLyrics,
    this.karaokeStatus,
  });

  KaraokeStatus get status => KaraokeStatusInfo.fromApi(karaokeStatus);

  factory KaraokeCatalogSong.fromJson(Map<String, dynamic> json) {
    return KaraokeCatalogSong(
      songId: _readRequiredString(json['song_id']),
      title: _readString(json['title'], fallback: 'Canción sin título'),
      duration: _readDouble(json['duration']),
      thumbnailUrl: _readNullableString(json['thumbnail_url']),
      hasLyrics: json['has_lyrics'] == true,
      karaokeStatus: json['karaoke_status'] as String?,
    );
  }
}

class KaraokeLibraryItem {
  final String karaokeId;
  final String songId;
  final String title;
  final String? thumbnailUrl;
  final String status;
  final DateTime? grantedAt;

  const KaraokeLibraryItem({
    required this.karaokeId,
    required this.songId,
    required this.title,
    this.thumbnailUrl,
    required this.status,
    this.grantedAt,
  });

  KaraokeStatus get karaokeStatus => KaraokeStatusInfo.fromApi(status);

  KaraokeLibraryItem copyWith({String? status}) {
    return KaraokeLibraryItem(
      karaokeId: karaokeId,
      songId: songId,
      title: title,
      thumbnailUrl: thumbnailUrl,
      status: status ?? this.status,
      grantedAt: grantedAt,
    );
  }

  factory KaraokeLibraryItem.fromJson(Map<String, dynamic> json) {
    return KaraokeLibraryItem(
      karaokeId: _readRequiredString(json['karaoke_id']),
      songId: _readRequiredString(json['song_id']),
      title: _readString(json['song_title'], fallback: 'Karaoke'),
      thumbnailUrl: _readNullableString(json['thumbnail_url']),
      status: _readString(json['status'], fallback: 'queued'),
      grantedAt: _readDateTime(json['granted_at']),
    );
  }
}

class KaraokeGenerateResult {
  final String karaokeId;
  final String status;
  final String? processingStage;
  final bool alreadyOwned;

  const KaraokeGenerateResult({
    required this.karaokeId,
    required this.status,
    this.processingStage,
    required this.alreadyOwned,
  });

  factory KaraokeGenerateResult.fromJson(Map<String, dynamic> json) {
    return KaraokeGenerateResult(
      karaokeId: _readRequiredString(json['karaoke_id']),
      status: _readString(json['status'], fallback: 'queued'),
      processingStage: _readNullableString(json['processing_stage']),
      alreadyOwned: json['already_owned'] == true,
    );
  }
}

String _readRequiredString(Object? value) {
  final result = _readNullableString(value);
  if (result == null) {
    throw const FormatException('Falta un identificador de Karaoke');
  }
  return result;
}

String _readString(Object? value, {required String fallback}) =>
    _readNullableString(value) ?? fallback;

String? _readNullableString(Object? value) {
  if (value == null) return null;
  final result = value.toString().trim();
  return result.isEmpty ? null : result;
}

double _readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

DateTime? _readDateTime(Object? value) {
  final text = _readNullableString(value);
  return text == null ? null : DateTime.tryParse(text);
}
