import 'dart:convert';

import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/config/humming_config.dart';
import 'package:flutter_application_1/models/humming.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:http/http.dart' as http;

class HummingServiceException implements Exception {
  final int statusCode;
  final String message;

  const HummingServiceException(this.statusCode, this.message);

  @override
  String toString() => 'HummingServiceException($statusCode): $message';
}

class HummingService {
  static String get _base => '${AppConfig.baseUrl}/api/humming';

  static Future<HummingJob> uploadHumming({
    required String filePath,
    String? title,
  }) async {
    final uri = Uri.parse('$_base/');
    final response = await AuthService.authenticatedMultipartRequest(
      uri,
      requestBuilder: (accessToken) async {
        final request = http.MultipartRequest('POST', uri);
        if (accessToken != null) {
          request.headers['Authorization'] = 'Bearer $accessToken';
        }
        if (title?.trim().isNotEmpty == true) {
          request.fields['title'] = title!.trim();
        }
        request.files.add(await http.MultipartFile.fromPath('file', filePath));
        return request;
      },
    );
    _ensureSuccess(response);
    return HummingJob.fromJson(_decodeMap(response));
  }

  static Future<List<HummingJob>> getJobs() async {
    final response =
        await AuthService.authenticatedRequest('GET', Uri.parse('$_base/'));
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body);
    final values = decoded is List
        ? decoded
        : decoded is Map && decoded['results'] is List
            ? decoded['results'] as List
            : null;
    if (values == null) {
      throw const FormatException('Formato de historial de tarareos inválido.');
    }
    return values
        .whereType<Map>()
        .map((item) => HummingJob.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<HummingJob> getJob(String id) async {
    final response =
        await AuthService.authenticatedRequest('GET', Uri.parse('$_base/$id/'));
    _ensureSuccess(response);
    return HummingJob.fromJson(_decodeMap(response));
  }

  static Future<HummingChooseResult> chooseVersion(
    String jobId, {
    required int version,
    String? title,
  }) async {
    final body = <String, dynamic>{
      'version': version,
      if (title?.trim().isNotEmpty == true) 'title': title!.trim(),
    };
    final response = await AuthService.authenticatedRequest(
      'POST',
      Uri.parse('$_base/$jobId/choose/'),
      body: jsonEncode(body),
    );
    _ensureSuccess(response);
    return HummingChooseResult.fromJson(_decodeMap(response));
  }

  static Map<String, dynamic> _decodeMap(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const FormatException('Respuesta de tarareo inválida.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  static void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw HummingServiceException(
      response.statusCode,
      HummingConfig.errorMessage(statusCode: response.statusCode),
    );
  }
}
