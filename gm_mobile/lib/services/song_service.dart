import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/models/song.dart';
import 'package:flutter_application_1/models/song_generation.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class SongServiceException implements Exception {
  final int statusCode;
  final String message;

  const SongServiceException(this.statusCode, this.message);

  @override
  String toString() => 'SongServiceException($statusCode): $message';
}

class SongService {
  static String _detail(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['detail'] != null) {
        return data['detail'].toString();
      }
    } catch (_) {
      // Conserva el mensaje genérico para respuestas no JSON.
    }
    return 'No se pudo procesar la solicitud.';
  }

  static void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SongServiceException(response.statusCode, _detail(response));
    }
  }

  // ─── Crear una canción ────────────────────────────────────
  static Future<SongGenerationResult> generateSong(
    SongGenerationRequest request,
  ) async {
    final response = await AuthService.authenticatedRequest(
      'POST',
      Uri.parse('${AppConfig.baseUrl}/api/songs/generate/'),
      body: jsonEncode(request.toJson()),
    );
    _ensureSuccess(response);
    return SongGenerationResult.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body) as Map),
    );
  }

  // ─── Estado de una generación ────────────────────────────
  static Future<SongGenerationJob> getGenerationJob(String jobId) async {
    final response = await AuthService.authenticatedRequest(
      'GET',
      Uri.parse('${AppConfig.baseUrl}/api/songs/jobs/$jobId/'),
    );
    _ensureSuccess(response);
    return SongGenerationJob.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body) as Map),
    );
  }

  // ─── Historial de generaciones ────────────────────────────
  static Future<List<SongGenerationJob>> getGenerationJobs({
    bool activeOnly = false,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/api/songs/jobs/').replace(
      queryParameters: activeOnly ? {'active': '1'} : null,
    );
    final response = await AuthService.authenticatedRequest('GET', uri);
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body);
    final values = decoded is List
        ? decoded
        : decoded is Map && decoded['results'] is List
            ? decoded['results'] as List
            : null;
    if (values == null) {
      throw const FormatException(
          'Formato de historial de generaciones inválido.');
    }
    return values
        .whereType<Map>()
        .map((item) => SongGenerationJob.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  // ─── Biblioteca del usuario ───────────────────────────────
  static Future<List<LibrarySong>> getLibrary(
      {bool throwOnError = false}) async {
    try {
      final response = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse("${AppConfig.baseUrl}/api/songs/library/"),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((j) => LibrarySong.fromJson(j)).toList();
      }
      debugPrint(
          "Error en getLibrary (Status ${response.statusCode}): ${response.body}");
      if (throwOnError) {
        throw Exception('No se pudo cargar la biblioteca.');
      }
      return [];
    } catch (e, stack) {
      debugPrint("Excepción en getLibrary: $e");
      debugPrint(stack.toString());
      if (throwOnError) rethrow;
      return [];
    }
  }

  // ─── URL firmada para reproducir ─────────────────────────
  static Future<String?> getPlayUrl(String songId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse("${AppConfig.baseUrl}/api/songs/$songId/play-url/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['url'];
      }
      return null;
    } catch (e) {
      debugPrint("Excepción en getPlayUrl: $e");
      return null;
    }
  }

  // ─── URL firmada para thumbnail ───────────────────────────
  static Future<String?> getThumbnailUrl(String songId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse("${AppConfig.baseUrl}/api/songs/$songId/thumbnail-url/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['url'];
      }
      return null;
    } catch (e) {
      debugPrint("Excepción en getThumbnailUrl: $e");
      return null;
    }
  }

  // ─── Eliminar canción ─────────────────────────────────────
  static Future<bool> deleteSong(String songId) async {
    try {
      final response = await AuthService.authenticatedRequest(
        'DELETE',
        Uri.parse("${AppConfig.baseUrl}/api/songs/$songId/"),
      );

      return response.statusCode == 204 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Excepción en deleteSong: $e");
      return false;
    }
  }

  // ─── Publicar / despublicar ───────────────────────────────
  static Future<bool> togglePublic(String songId, bool isPublic) async {
    try {
      final response = await AuthService.authenticatedRequest(
        'PATCH',
        Uri.parse("${AppConfig.baseUrl}/api/songs/$songId/"),
        body: jsonEncode({"is_public": isPublic}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Excepción en togglePublic: $e");
      return false;
    }
  }
}
