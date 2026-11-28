import 'package:flutter_application_1/config/song_creation_config.dart';

class SongGenerationRequest {
  final String title;
  final String? description;
  final String? prompt;
  final String? lyrics;
  final String? describedLyrics;
  final double audioDuration;
  final SongVocalType vocalType;
  final SongLanguage language;
  final bool instrumental;
  final double guidanceScale;
  final int inferStep;

  const SongGenerationRequest({
    required this.title,
    this.description,
    this.prompt,
    this.lyrics,
    this.describedLyrics,
    this.audioDuration = SongCreationConfig.defaultDuration,
    this.vocalType = SongCreationConfig.defaultVocalType,
    this.language = SongCreationConfig.defaultLanguage,
    this.instrumental = false,
    this.guidanceScale = SongCreationConfig.defaultGuidanceScale,
    this.inferStep = SongCreationConfig.defaultInferStep,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (description != null) 'description': description,
      if (prompt != null) 'prompt': prompt,
      if (lyrics != null) 'lyrics': lyrics,
      if (describedLyrics != null) 'described_lyrics': describedLyrics,
      'audio_duration': audioDuration,
      'vocal_type': vocalType.apiValue,
      'language': language.apiValue,
      'instrumental': instrumental,
      'guidance_scale': guidanceScale,
      'infer_step': inferStep,
    };
  }
}

enum SongGenerationStatus {
  queued,
  processing,
  ready,
  noCredits,
  error,
}

extension SongGenerationStatusValue on SongGenerationStatus {
  String get apiValue => switch (this) {
        SongGenerationStatus.queued => 'queued',
        SongGenerationStatus.processing => 'processing',
        SongGenerationStatus.ready => 'ready',
        SongGenerationStatus.noCredits => 'no_credits',
        SongGenerationStatus.error => 'error',
      };

  static SongGenerationStatus fromApi(Object? value) {
    return switch ('$value'.trim().toLowerCase()) {
      'queued' => SongGenerationStatus.queued,
      'processing' => SongGenerationStatus.processing,
      'ready' || 'completed' => SongGenerationStatus.ready,
      'no_credits' => SongGenerationStatus.noCredits,
      'error' || 'failed' => SongGenerationStatus.error,
      _ => SongGenerationStatus.error,
    };
  }
}

class SongGenerationResult {
  final String jobId;
  final String songId;
  final String status;

  const SongGenerationResult({
    required this.jobId,
    required this.songId,
    required this.status,
  });

  SongGenerationStatus get normalizedStatus =>
      SongGenerationStatusValue.fromApi(status);

  factory SongGenerationResult.fromJson(Map<String, dynamic> json) {
    return SongGenerationResult(
      jobId:
          _requiredString(json['job_id'], 'Falta el identificador del trabajo'),
      songId: _requiredString(
          json['song_id'], 'Falta el identificador de la canción'),
      status: _string(json['status'], 'queued'),
    );
  }
}

class SongGenerationJob {
  final String id;
  final String status;
  final String? songId;
  final String title;
  final String songTitle;
  final String? errorMessage;
  final DateTime? createdAt;

  const SongGenerationJob({
    required this.id,
    required this.status,
    this.songId,
    required this.title,
    required this.songTitle,
    this.errorMessage,
    this.createdAt,
  });

  SongGenerationStatus get normalizedStatus =>
      SongGenerationStatusValue.fromApi(status);

  factory SongGenerationJob.fromJson(Map<String, dynamic> json) {
    return SongGenerationJob(
      id: _requiredString(json['id'], 'Falta el identificador del trabajo'),
      status: _string(json['status'], 'queued'),
      songId: _nullableString(json['song_id']),
      title: _string(json['title'], 'Generación de canción'),
      songTitle: _string(json['song_title'], 'Canción'),
      errorMessage: _nullableString(json['error_message']),
      createdAt: _dateTime(json['created_at']),
    );
  }
}

String _requiredString(Object? value, String message) {
  final result = _nullableString(value);
  if (result == null) throw FormatException(message);
  return result;
}

String _string(Object? value, String fallback) =>
    _nullableString(value) ?? fallback;

String? _nullableString(Object? value) {
  if (value == null) return null;
  final result = value.toString().trim();
  return result.isEmpty ? null : result;
}

DateTime? _dateTime(Object? value) {
  final text = _nullableString(value);
  return text == null ? null : DateTime.tryParse(text);
}
