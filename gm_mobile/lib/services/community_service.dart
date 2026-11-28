import 'dart:convert';
import 'package:flutter_application_1/config/app_config.dart';
import 'package:flutter_application_1/services/auth_service.dart';

import 'package:flutter_application_1/models/community_models.dart';

class CommunityService {
  // ── Feed público ──────────────────────────────────────────────────────────
  static Future<CommunityFeedResult?> getFeed({
    int page = 1,
    String tag = '',
    String search = '',
  }) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/api/community/feed/').replace(
        queryParameters: {
          'page': '$page',
          if (tag.isNotEmpty) 'tag': tag,
          if (search.isNotEmpty) 'search': search,
        },
      );
      final res = await AuthService.authenticatedRequest('GET', uri);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final results = (body['results'] as List)
            .map((j) => CommunitySongModel.fromJson(j))
            .toList();
        return CommunityFeedResult(
          results: results,
          hasNext: body['has_next'] ?? false,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── Estadísticas ──────────────────────────────────────────────────────────
  static Future<CommunityStatsModel?> getStats() async {
    try {
      final res = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse('${AppConfig.baseUrl}/api/community/stats/'),
      );
      if (res.statusCode == 200) {
        return CommunityStatsModel.fromJson(
            jsonDecode(res.body) as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── URL firmada para reproducir ───────────────────────────────────────────
  static Future<String?> getPlayUrl(String songId) async {
    try {
      final res = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse('${AppConfig.baseUrl}/api/songs/$songId/play-url/'),
      );
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as Map<String, dynamic>)['url'] as String?;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── URL firmada para thumbnail ────────────────────────────────────────────
  static Future<String?> getThumbnailUrl(String songId) async {
    try {
      final res = await AuthService.authenticatedRequest(
        'GET',
        Uri.parse('${AppConfig.baseUrl}/api/songs/$songId/thumbnail-url/'),
      );
      if (res.statusCode == 200) {
        return (jsonDecode(res.body) as Map<String, dynamic>)['url'] as String?;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── Toggle like ───────────────────────────────────────────────────────────
  static Future<LikeResult?> toggleLike(String songId) async {
    try {
      final res = await AuthService.authenticatedRequest(
        'POST',
        Uri.parse('${AppConfig.baseUrl}/api/community/$songId/like/'),
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        return LikeResult(
          liked: body['liked'] ?? false,
          likeCount: body['like_count'] ?? 0,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // ── Registrar reproducción ────────────────────────────────────────────────
  static Future<void> recordPlay(String songId,
      {int durationSeconds = 0}) async {
    try {
      await AuthService.authenticatedRequest(
        'POST',
        Uri.parse('${AppConfig.baseUrl}/api/community/$songId/play/'),
        body: jsonEncode({'duration_seconds': durationSeconds}),
      );
    } catch (_) {}
  }
}
