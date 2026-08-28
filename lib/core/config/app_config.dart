import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads the AI credential from a bundled `.env` first, then from
/// `--dart-define=GEMINI_API_KEY=...`. Never hardcoded.
abstract final class AppConfig {
  static const _dartDefineKey = String.fromEnvironment('GEMINI_API_KEY');

  static String _fileKey = '';

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
      _fileKey = dotenv.maybeGet('GEMINI_API_KEY')?.trim() ?? '';
    } catch (error) {
      debugPrint('Dishly: no .env found, falling back to dart-define. $error');
      _fileKey = '';
    }
  }

  static String get geminiApiKey =>
      _fileKey.isNotEmpty ? _fileKey : _dartDefineKey.trim();

  static bool get hasAiCredentials => geminiApiKey.isNotEmpty;

  static const geminiModel = 'gemini-2.5-flash';
}
