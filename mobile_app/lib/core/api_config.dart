import 'package:flutter/foundation.dart';

/// Resolves the backend base URL for the current platform.
///
/// Override it at build/run time with:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000`
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) {
      return _override;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulators reach the host machine through 10.0.2.2.
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
}
