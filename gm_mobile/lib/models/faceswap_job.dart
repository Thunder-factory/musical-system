import 'package:flutter_application_1/models/faceswap.dart';

class FaceTarget {
  final double referenceTimeSeconds;
  final double faceX;
  final double faceY;

  const FaceTarget({
    required this.referenceTimeSeconds,
    required this.faceX,
    required this.faceY,
  });

  FaceTarget copyWith({double? referenceTimeSeconds}) => FaceTarget(
        referenceTimeSeconds: referenceTimeSeconds ?? this.referenceTimeSeconds,
        faceX: faceX,
        faceY: faceY,
      );
}

class FaceSwapTemplate {
  final String id;
  final String title;
  final double durationSeconds;
  final bool hasReference;
  final String? thumbnailUrl;
  final String? previewUrl;

  const FaceSwapTemplate({
    required this.id,
    required this.title,
    required this.durationSeconds,
    required this.hasReference,
    this.thumbnailUrl,
    this.previewUrl,
  });

  factory FaceSwapTemplate.fromJson(Map<String, dynamic> json) {
    return FaceSwapTemplate(
      id: _requiredString(json['id']),
      title: _string(json['title'], 'Plantilla'),
      durationSeconds: _double(json['duration_seconds']),
      hasReference: json['has_reference'] == true,
      thumbnailUrl: _nullableString(json['thumbnail_url']),
      previewUrl: _nullableString(json['preview_url']),
    );
  }
}

class FaceSwapJob {
  final String id;
  final String sourceType;
  final FaceSwapTemplate? template;
  final String sourceVideoFilename;
  final double? sourceDurationSeconds;
  final double? referenceTimeSeconds;
  final double? targetFaceX;
  final double? targetFaceY;
  final String modelUsed;
  final String? remoteJobId;
  final String status;
  final int progressPercent;
  final int creditsUsed;
  final String? errorMessage;
  final bool hasResult;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const FaceSwapJob({
    required this.id,
    required this.sourceType,
    this.template,
    required this.sourceVideoFilename,
    this.sourceDurationSeconds,
    this.referenceTimeSeconds,
    this.targetFaceX,
    this.targetFaceY,
    required this.modelUsed,
    this.remoteJobId,
    required this.status,
    required this.progressPercent,
    required this.creditsUsed,
    this.errorMessage,
    required this.hasResult,
    this.createdAt,
    this.startedAt,
    this.completedAt,
  });

  FaceSwapStatus? get normalizedStatus =>
      FaceSwapContract.statusFromApi(status);

  factory FaceSwapJob.fromJson(Map<String, dynamic> json) {
    final templateData = json['template'];
    return FaceSwapJob(
      id: _requiredString(json['id']),
      sourceType: _string(json['source_type'], 'upload'),
      template: templateData is Map
          ? FaceSwapTemplate.fromJson({
              'id': templateData['id'],
              'title': templateData['title'],
              'duration_seconds': 0,
              'has_reference': false,
            })
          : null,
      sourceVideoFilename: _string(json['source_video_filename'], 'Video'),
      sourceDurationSeconds: _nullableDouble(json['source_duration_seconds']),
      referenceTimeSeconds: _nullableDouble(json['ref_time_s']),
      targetFaceX: _nullableDouble(json['target_face_x']),
      targetFaceY: _nullableDouble(json['target_face_y']),
      modelUsed: _string(json['model_used'], ''),
      remoteJobId: _nullableString(json['remote_job_id']),
      status: _string(json['status'], 'queued'),
      progressPercent: _int(json['progress_pct']),
      creditsUsed: _int(json['credits_used']),
      errorMessage: _nullableString(json['error_message']),
      hasResult: json['has_result'] == true,
      createdAt: _dateTime(json['created_at']),
      startedAt: _dateTime(json['started_at']),
      completedAt: _dateTime(json['completed_at']),
    );
  }
}

class FaceSwapResult {
  final String url;

  const FaceSwapResult({required this.url});

  factory FaceSwapResult.fromJson(Map<String, dynamic> json) {
    final url = _nullableString(json['url']);
    if (url == null) {
      throw const FormatException(
          'La respuesta no contiene la URL del resultado');
    }
    return FaceSwapResult(url: url);
  }
}

String _requiredString(Object? value) {
  final result = _nullableString(value);
  if (result == null) {
    throw const FormatException(
        'La respuesta no contiene un identificador válido');
  }
  return result;
}

String _string(Object? value, String fallback) =>
    _nullableString(value) ?? fallback;

String? _nullableString(Object? value) {
  if (value == null) return null;
  final result = value.toString().trim();
  return result.isEmpty ? null : result;
}

double _double(Object? value) => double.tryParse('$value') ?? 0;

double? _nullableDouble(Object? value) =>
    value == null ? null : double.tryParse('$value');

int _int(Object? value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

DateTime? _dateTime(Object? value) {
  final text = _nullableString(value);
  return text == null ? null : DateTime.tryParse(text);
}
