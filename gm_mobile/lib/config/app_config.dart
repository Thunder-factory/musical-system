import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get baseUrl {
    final value = dotenv.env['API_BASE_URL']?.trim();
    if (value == null || value.isEmpty) {
      throw StateError('Falta API_BASE_URL en gm_mobile/.env');
    }
    return value.replaceFirst(RegExp(r'/+$'), '');
  }
}
