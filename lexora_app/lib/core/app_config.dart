import 'package:shared_preferences/shared_preferences.dart';

/// Backend API configuration.
///
/// For production APKs, pass `--dart-define=API_BASE_URL=https://your-backend.example.com/api`
/// at build time so the APK connects directly over HTTPS without localhost.
class AppConfig {
  static const String _prefKeyBaseUrl = 'lexora_api_base_url';

  /// Compile-time override passed via --dart-define=API_BASE_URL=...
  static const String envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Default deployed HTTPS backend on Railway (works anywhere without laptop/USB).
  /// Can still be overridden at build time via --dart-define=API_BASE_URL=...
  /// or changed live inside the app via Server Settings.
  static const String defaultDevUrl =
      'https://lexora-production-20103897.up.railway.app/api';

  static String _activeBaseUrl = envBaseUrl.isNotEmpty ? envBaseUrl : defaultDevUrl;

  static String get baseUrl => _activeBaseUrl;

  static bool get isHttps => _activeBaseUrl.toLowerCase().startsWith('https://');

  static bool get isLocalhost =>
      _activeBaseUrl.contains('localhost') || _activeBaseUrl.contains('127.0.0.1');

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKeyBaseUrl);
    if (saved != null && saved.trim().isNotEmpty) {
      _activeBaseUrl = _normalize(saved);
    } else if (envBaseUrl.isNotEmpty) {
      _activeBaseUrl = _normalize(envBaseUrl);
    }
  }

  static Future<void> setBaseUrl(String url) async {
    final normalized = _normalize(url);
    _activeBaseUrl = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyBaseUrl, normalized);
  }

  static String _normalize(String raw) {
    var s = raw.trim();
    if (s.endsWith('/')) s = s.substring(0, s.length - 1);
    if (!s.endsWith('/api')) s = '$s/api';
    return s;
  }

  /// Resolve a relative API download path (e.g. `/api/reports/123/download`) into a full URL.
  static String resolveUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final origin = _activeBaseUrl.endsWith('/api')
        ? _activeBaseUrl.substring(0, _activeBaseUrl.length - 4)
        : _activeBaseUrl;
    return '$origin$path';
  }
}
