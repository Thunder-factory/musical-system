import 'dart:convert';

import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/models/karaoke.dart';
import 'package:flutter_application_1/models/karaoke_playback.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class KaraokeServiceException implements Exception {
  final String message;
  final int? statusCode;

  const KaraokeServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class KaraokeService {
  static String get _base => '${AppConfig.baseUrl}/api/karaoke';

  static Future<List<KaraokeCatalogSong>> getCatalog() async {
    try {
      final response = await _request('GET', '$_base/catalog/');
      _ensureSuccess(response, 'No se pudo cargar el catálogo de Karaoke.');
      final data = jsonDecode(response.body);
      if (data is! List) {
        throw const FormatException(
            'El catálogo de Karaoke tiene un formato inválido');
      }
      return data
          .whereType<Map>()
          .map((item) =>
              KaraokeCatalogSong.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on KaraokeServiceException {
      rethrow;
    }
  }

  static Future<List<KaraokeLibraryItem>> getLibrary() async {
    try {
      final response = await _request('GET', '$_base/my-library/');
      _ensureSuccess(response, 'No se pudo cargar tu biblioteca de Karaoke.');
      final data = jsonDecode(response.body);
      if (data is! List) {
        throw const FormatException(
            'La biblioteca de Karaoke tiene un formato inválido');
      }
      return data
          .whereType<Map>()
          .map((item) =>
              KaraokeLibraryItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on KaraokeServiceException {
      rethrow;
    }
  }

  static Future<KaraokeGenerateResult?> generate(String songId) async {
    try {
      final response = await _request('POST', '$_base/songs/$songId/generate/');
      if (!_isSuccess(response)) return null;
      final data = jsonDecode(response.body);
      if (data is! Map) return null;
      return KaraokeGenerateResult.fromJson(Map<String, dynamic>.from(data));
    } on Object {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getStatus(String karaokeId) async {
    try {
      final response = await _request('GET', '$_base/$karaokeId/status/');
      if (!_isSuccess(response)) return null;
      final data = jsonDecode(response.body);
      return data is Map ? Map<String, dynamic>.from(data) : null;
    } on Object {
      return null;
    }
  }

  static Future<KaraokePlayback?> getPlay(String karaokeId) async {
    try {
      final response = await _request('GET', '$_base/$karaokeId/play/');
      if (!_isSuccess(response)) return null;
      final data = jsonDecode(response.body);
      if (data is! Map) return null;
      return KaraokePlayback.fromJson(Map<String, dynamic>.from(data));
    } on Object {
      return null;
    }
  }

  static Future<dynamic> _request(String method, String url) {
    return AuthService.authenticatedRequest(method, Uri.parse(url));
  }

  static bool _isSuccess(dynamic response) =>
      response.statusCode >= 200 && response.statusCode < 300;

  static void _ensureSuccess(dynamic response, String message) {
    if (!_isSuccess(response)) {
      throw KaraokeServiceException(message, statusCode: response.statusCode);
    }
  }
}
