import 'dart:convert';

import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/models/faceswap.dart';
import 'package:flutter_application_1/models/faceswap_job.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class FaceSwapServiceException implements Exception {
  final int? statusCode;
  final String message;

  const FaceSwapServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class FaceSwapService {
  static String get _base => '${AppConfig.baseUrl}/api/faceswap';

  static Future<List<FaceSwapTemplate>> getTemplates() async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('$_base/templates/'),
    );
    _ensureSuccess(response);
    final data = _decode(response);
    if (data is! List) throw const FormatException('Catálogo inválido');
    return data
        .whereType<Map>()
        .map((item) =>
            FaceSwapTemplate.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<List<FaceSwapJob>> getJobs() async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('$_base/jobs/'),
    );
    _ensureSuccess(response);
    final data = _decode(response);
    if (data is! List) throw const FormatException('Historial inválido');
    return data
        .whereType<Map>()
        .map((item) => FaceSwapJob.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<FaceSwapJob> createJob({
    required XFile photo,
    required bool consent,
    String? templateId,
    XFile? video,
    FaceTarget? target,
  }) async {
    if ((templateId == null) == (video == null)) {
      throw const FaceSwapServiceException(
        'Elige una plantilla o sube un video, pero no ambos.',
      );
    }
    late final http.Response response;
    try {
      response = await AuthService.authenticatedMultipartRequest(
        Uri.parse('$_base/jobs/'),
        requestBuilder: (accessToken) async {
          final request =
              http.MultipartRequest('POST', Uri.parse('$_base/jobs/'));
          if (accessToken != null) {
            request.headers['Authorization'] = 'Bearer $accessToken';
          }
          request.fields['consent'] = consent ? 'true' : 'false';
          if (templateId != null) request.fields['template_id'] = templateId;
          if (target != null) {
            request.fields['ref_time_s'] = '${target.referenceTimeSeconds}';
            request.fields['face_x'] = '${target.faceX}';
            request.fields['face_y'] = '${target.faceY}';
          }
          request.files.add(await http.MultipartFile.fromPath(
            'photo',
            photo.path,
            filename: photo.name,
          ));
          if (video != null) {
            request.files.add(await http.MultipartFile.fromPath(
              'video',
              video.path,
              filename: video.name,
            ));
          }
          return request;
        },
      );
    } on FaceSwapServiceException {
      rethrow;
    } on Object {
      throw FaceSwapServiceException(
        FaceSwapContract.errorMessage(),
      );
    }
    _ensureSuccess(response);
    final data = _decode(response);
    if (data is! Map) {
      throw const FormatException('Respuesta de FaceSwap inválida');
    }
    final jobId = data['job_id'];
    if (jobId == null) {
      throw const FormatException('La respuesta no contiene job_id');
    }
    return getJob('$jobId');
  }

  static Future<FaceSwapJob> getJob(String id) async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('$_base/jobs/$id/'),
    );
    _ensureSuccess(response);
    return FaceSwapJob.fromJson(_decodeMap(response));
  }

  static Future<FaceSwapResult> getResultUrl(String id,
      {bool download = false}) async {
    final uri = Uri.parse('$_base/jobs/$id/result-url/').replace(
      queryParameters: download ? {'download': '1'} : null,
    );
    final response = await AuthService.authenticatedRequest('GET', uri);
    _ensureSuccess(response);
    return FaceSwapResult.fromJson(_decodeMap(response));
  }

  static dynamic _decode(http.Response response) => jsonDecode(response.body);

  static Map<String, dynamic> _decodeMap(http.Response response) {
    final data = _decode(response);
    if (data is! Map) {
      throw const FormatException('Respuesta de FaceSwap inválida');
    }
    return Map<String, dynamic>.from(data);
  }

  static void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    String? backendMessage;
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['error'] is String) {
        backendMessage = data['error'] as String;
      }
    } catch (_) {}
    throw FaceSwapServiceException(
      FaceSwapContract.errorMessage(
        statusCode: response.statusCode,
        backendMessage: backendMessage,
      ),
      statusCode: response.statusCode,
    );
  }
}
