import 'package:flutter_application_1/config/humming_config.dart';

class HummingVersion {
  final int number;
  final String? style;
  final String? variant;
  final double? score;
  final String audioUrl;
  final String? midiUrl;

  const HummingVersion({
    required this.number,
    required this.audioUrl,
    this.style,
    this.variant,
    this.score,
    this.midiUrl,
  });

  factory HummingVersion.fromJson(Map<String, dynamic> json) {
    return HummingVersion(
      number: _int(json['number'], fallback: 0),
      style: _nullableString(json['style']),
      variant: _nullableString(json['variant']),
      score: _double(json['score']),
      audioUrl: _string(json['audio_url']),
      midiUrl: _nullableString(json['midi_url']),
    );
  }
}

class HummingDownloads {
  final String? melodyMidiUrl;
  final String? scoreMusicXmlUrl;

  const HummingDownloads({this.melodyMidiUrl, this.scoreMusicXmlUrl});

  factory HummingDownloads.fromJson(Map<String, dynamic> json) {
    return HummingDownloads(
      melodyMidiUrl: _nullableString(json['melody_midi_url']),
      scoreMusicXmlUrl: _nullableString(json['score_musicxml_url']),
    );
  }
}

class HummingJob {
  final String id;
  final String title;
  final String status;
  final int progress;
  final String stage;
  final String? errorMessage;
  final String errorCode;
  final Map<String, dynamic> metadata;
  final List<HummingVersion> versions;
  final HummingDownloads downloads;
  final int? chosenVersion;
  final String? songId;
  final int creditsUsed;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const HummingJob({
    required this.id,
    required this.title,
    required this.status,
    required this.progress,
    required this.stage,
    this.errorMessage,
    this.errorCode = '',
    this.metadata = const {},
    this.versions = const [],
    this.downloads = const HummingDownloads(),
    this.chosenVersion,
    this.songId,
    this.creditsUsed = 0,
    this.createdAt,
    this.completedAt,
  });

  HummingStatus get normalizedStatus => HummingStatusValue.fromApi(status);

  bool get isActive =>
      normalizedStatus == HummingStatus.queued ||
      normalizedStatus == HummingStatus.processing;

  factory HummingJob.fromJson(Map<String, dynamic> json) {
    final rawVersions = json['versions'];
    final rawDownloads = json['downloads'];
    final rawMetadata = json['metadata'];

    return HummingJob(
      id: _requiredString(json['id'], 'Falta el identificador del tarareo'),
      title: _string(json['title'], fallback: 'Tarareo'),
      status: _string(json['status'], fallback: 'queued'),
      progress: _int(json['progress'], fallback: 0),
      stage: _string(json['stage']),
      errorMessage: _nullableString(json['error_message']),
      errorCode: _string(json['error_code']),
      metadata: rawMetadata is Map
          ? Map<String, dynamic>.from(rawMetadata)
          : const {},
      versions: rawVersions is List
          ? rawVersions
              .whereType<Map>()
              .map((item) =>
                  HummingVersion.fromJson(Map<String, dynamic>.from(item)))
              .toList()
          : const [],
      downloads: rawDownloads is Map
          ? HummingDownloads.fromJson(Map<String, dynamic>.from(rawDownloads))
          : const HummingDownloads(),
      chosenVersion: _intOrNull(json['chosen_version']),
      songId: _nullableString(json['song_id']),
      creditsUsed: _int(json['credits_used'], fallback: 0),
      createdAt: _dateTime(json['created_at']),
      completedAt: _dateTime(json['completed_at']),
    );
  }
}

class HummingChooseResult {
  final String songId;
  final String title;

  const HummingChooseResult({required this.songId, required this.title});

  factory HummingChooseResult.fromJson(Map<String, dynamic> json) {
    return HummingChooseResult(
      songId:
          _requiredString(json['id'], 'Falta el identificador de la canción'),
      title: _string(json['title'], fallback: 'Canción de tarareo'),
    );
  }
}

String _requiredString(Object? value, String message) {
  final result = _nullableString(value);
  if (result == null) throw FormatException(message);
  return result;
}

String _string(Object? value, {String fallback = ''}) =>
    _nullableString(value) ?? fallback;

String? _nullableString(Object? value) {
  if (value == null) return null;
  final result = value.toString().trim();
  return result.isEmpty ? null : result;
}

int _int(Object? value, {required int fallback}) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

int? _intOrNull(Object? value) {
  if (value == null) return null;
  return _int(value, fallback: 0);
}

double? _double(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse('$value');
}

DateTime? _dateTime(Object? value) {
  final text = _nullableString(value);
  return text == null ? null : DateTime.tryParse(text);
}
