import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/config/app_config.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static Future<String?>? _refreshInFlight;

  static Future<String> _deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString('push_device_id');
    if (existing != null && existing.isNotEmpty) return existing;

    final id =
        'mobile-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';
    await prefs.setString('push_device_id', id);
    return id;
  }

  static String _platformName() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'unknown';
    }
  }

  // ─── Login ────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      final uri = Uri.parse("${AppConfig.baseUrl}/api/auth/login/");
      const body = {"email": "[redacted]", "password": "[redacted]"};
      _logRequest('POST', uri, body: body);
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
      _logResponse(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final accessToken = data['access'] as String?;
        final refreshToken = data['refresh'] as String?;

        if (accessToken == null || refreshToken == null) return null;

        await _storage.write(key: 'access_token', value: accessToken);
        await _storage.write(key: 'refresh_token', value: refreshToken);

        final user = await _fetchProfile(accessToken);
        if (user == null) {
          await _clearSession();
          return null;
        }
        await _saveUser(user);
        data['user'] = user;

        // ─── Enviar token FCM al backend ──────────────────
        await _sendFcmToken(accessToken);

        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ─── Restaurar y validar la sesión persistida ─────────────
  static Future<Map<String, dynamic>?> restoreSession() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      return null;
    }

    var user = await _fetchProfile(accessToken);
    if (user != null) {
      await _saveUser(user);
      await _sendFcmToken(accessToken);
      return user;
    }

    final renewedAccessToken = await _refreshAccessToken(refreshToken);
    if (renewedAccessToken == null) {
      await _clearSession();
      return null;
    }

    user = await _fetchProfile(renewedAccessToken);
    if (user == null) {
      await _clearSession();
      return null;
    }

    await _saveUser(user);
    await _sendFcmToken(renewedAccessToken);
    return user;
  }

  static Future<Map<String, dynamic>?> _fetchProfile(
    String accessToken,
  ) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/api/auth/me/');
      _logRequest('GET', uri, authenticated: true);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );
      _logResponse(response);

      if (response.statusCode != 200) return null;
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _refreshAccessToken(String refreshToken) async {
    final currentRefresh = _refreshInFlight;
    if (currentRefresh != null) return currentRefresh;

    final refreshFuture = _performRefresh(refreshToken);
    _refreshInFlight = refreshFuture;
    try {
      return await refreshFuture;
    } finally {
      if (identical(_refreshInFlight, refreshFuture)) {
        _refreshInFlight = null;
      }
    }
  }

  static Future<String?> _performRefresh(String refreshToken) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/api/auth/refresh/');
      _logRequest('POST', uri, body: {'refresh': '[redacted]'});
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );
      _logResponse(response);

      if (response.statusCode != 200) return null;
      final accessToken =
          (jsonDecode(response.body)['access'] as String?)?.trim();
      if (accessToken == null || accessToken.isEmpty) return null;

      await _storage.write(key: 'access_token', value: accessToken);
      return accessToken;
    } catch (_) {
      return null;
    }
  }

  /// Ejecuta una solicitud y renueva el access token una vez si Django
  /// responde 401. Las llamadas concurrentes comparten la misma renovación.
  static Future<http.Response> authenticatedRequest(
    String method,
    Uri uri, {
    Object? body,
  }) async {
    var accessToken = await getAccessToken();
    var response = await _sendRequest(method, uri, accessToken, body);

    if (response.statusCode != 401) return response;

    final latestAccessToken = await getAccessToken();
    if (latestAccessToken != null && latestAccessToken != accessToken) {
      response = await _sendRequest(method, uri, latestAccessToken, body);
      if (response.statusCode != 401) return response;
      accessToken = latestAccessToken;
    }

    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return response;

    final renewedAccessToken = await _refreshAccessToken(refreshToken);
    if (renewedAccessToken == null) {
      await _clearSession();
      return response;
    }

    return _sendRequest(method, uri, renewedAccessToken, body);
  }

  /// Ejecuta una solicitud multipart y renueva el access token una vez si
  /// Django responde 401. El builder reconstruye el formulario para que la
  /// petición pueda repetirse sin reutilizar un stream consumido.
  static Future<http.Response> authenticatedMultipartRequest(
    Uri uri, {
    required Future<http.MultipartRequest> Function(String? accessToken)
        requestBuilder,
  }) async {
    var accessToken = await getAccessToken();
    var response =
        await _sendMultipartRequest(uri, requestBuilder, accessToken);
    if (response.statusCode != 401) return response;

    final latestAccessToken = await getAccessToken();
    if (latestAccessToken != null && latestAccessToken != accessToken) {
      response = await _sendMultipartRequest(
        uri,
        requestBuilder,
        latestAccessToken,
      );
      if (response.statusCode != 401) return response;
      accessToken = latestAccessToken;
    }

    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return response;
    final renewedAccessToken = await _refreshAccessToken(refreshToken);
    if (renewedAccessToken == null) {
      await _clearSession();
      return response;
    }
    return _sendMultipartRequest(uri, requestBuilder, renewedAccessToken);
  }

  static Future<http.Response> _sendMultipartRequest(
    Uri uri,
    Future<http.MultipartRequest> Function(String? accessToken) requestBuilder,
    String? accessToken,
  ) async {
    final request = await requestBuilder(accessToken);
    _logRequest('POST', uri, authenticated: accessToken != null);
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    _logResponse(response);
    return response;
  }

  static Future<http.Response> _sendRequest(
    String method,
    Uri uri,
    String? accessToken,
    Object? body,
  ) async {
    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json';
    if (accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (body != null) request.body = body.toString();
    _logRequest(method, uri, body: body, authenticated: accessToken != null);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    _logResponse(response);
    return response;
  }

  static Future<void> _saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  // ─── Enviar FCM token al backend ──────────────────────────
  static Future<bool> _sendFcmToken(String accessToken) async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) return false;
      final deviceId = await _deviceId();

      final uri = Uri.parse("${AppConfig.baseUrl}/api/auth/fcm-token/");
      _logRequest('POST', uri,
          body: {
            'fcm_token': '[redacted]',
            'platform': _platformName(),
            'device_id': deviceId,
          },
          authenticated: true);
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: jsonEncode({
          "fcm_token": fcmToken,
          "platform": _platformName(),
          "device_id": deviceId,
        }),
      );
      _logResponse(response);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      // Si falla no interrumpe el login
      return false;
    }
  }

  /// Solicita permisos y vuelve a registrar el dispositivo en Django.
  static Future<bool> enablePushNotifications() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return false;
    }

    final accessToken = await getAccessToken();
    if (accessToken == null) return false;
    return _sendFcmToken(accessToken);
  }

  /// Confirma que el permiso local y el token del dispositivo están activos.
  static Future<bool> isPushNotificationsEnabled() async {
    try {
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      final authorized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!authorized) return false;

      final response = await authenticatedRequest(
        'GET',
        Uri.parse('${AppConfig.baseUrl}/api/auth/fcm-token/'),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) return false;
      final data = jsonDecode(response.body);
      return data is Map &&
          (data['fcm_token'] as String?)?.trim().isNotEmpty == true;
    } catch (_) {
      return false;
    }
  }

  // ─── Getters ──────────────────────────────────────────────
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr == null) return null;
    return jsonDecode(userStr);
  }

  // ─── Logout ───────────────────────────────────────────────
  static Future<void> logout() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();

    if (accessToken != null && refreshToken != null) {
      try {
        final uri = Uri.parse('${AppConfig.baseUrl}/api/auth/logout/');
        final deviceId = await _deviceId();
        _logRequest('POST', uri,
            body: {
              'refresh': '[redacted]',
              'device_id': deviceId,
            },
            authenticated: true);
        final response = await http.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken',
          },
          body: jsonEncode({
            'refresh': refreshToken,
            'device_id': deviceId,
          }),
        );
        _logResponse(response);
      } catch (_) {
        // La sesión local se limpia aunque el backend no esté disponible.
      }
    }

    await _clearSession();
  }

  static Future<void> _clearSession() async {
    await _storage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // ─── Headers autenticados ─────────────────────────────────
  static Future<Map<String, String>> authHeaders() async {
    final token = await getAccessToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static void _logRequest(
    String method,
    Uri uri, {
    Object? body,
    bool authenticated = false,
  }) {
    if (!kDebugMode) return;
    debugPrint('''
┌─ HTTP REQUEST
│ $method $uri
│ authenticated: $authenticated
│ body:
${_indent(_sanitize(body))}
└─
''');
  }

  static void _logResponse(http.Response response) {
    if (!kDebugMode) return;
    debugPrint('''
┌─ HTTP RESPONSE
│ ${response.statusCode} ${response.request?.method ?? ''} ${response.request?.url ?? ''}
│ body:
${_indent(_sanitize(response.body))}
└─
''');
  }

  static String _sanitize(Object? value) {
    if (value == null) return '-';
    try {
      final decoded = value is String ? jsonDecode(value) : value;
      return const JsonEncoder.withIndent('  ')
          .convert(_sanitizeValue(decoded));
    } catch (_) {
      // Conserva una representación segura para cuerpos no JSON.
    }
    final text = value.toString();
    return text.length > 500 ? '${text.substring(0, 500)}…' : text;
  }

  static Object? _sanitizeValue(Object? value) {
    const sensitiveKeys = {
      'password',
      'refresh',
      'access',
      'token',
      'fcm_token',
      'firebase_token',
    };

    if (value is Map) {
      return value.map((key, item) {
        final name = key.toString().toLowerCase();
        return MapEntry(
          key.toString(),
          sensitiveKeys.contains(name) ? '[redacted]' : _sanitizeValue(item),
        );
      });
    }
    if (value is List) {
      return value.map(_sanitizeValue).toList();
    }
    return value;
  }

  static String _indent(String value) {
    return value.split('\n').map((line) => '│ $line').join('\n');
  }
}
