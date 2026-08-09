// ============================================================================
// ENVIRONMENT CONFIGURATION
// ============================================================================
// Base URL is supplied at build time so the same source builds against dev,
// staging, and production without code edits:
//
//   flutter run                                     -> Android emulator default
//   flutter run --dart-define=API_BASE_URL=...      -> any other host
//   flutter build apk --dart-define=API_BASE_URL=https://api.example.com/api/v1
//
// The default is the live production API so a release APK built without any
// --dart-define can never ship pointing at a developer's localhost. Local work
// against the Docker backend passes the emulator loopback explicitly:
//
//   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
class Env {
  const Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dfx-backend-lym0.onrender.com/api/v1',
  );

  /// Product images are served from `/media/<storage_path>` on the API host
  /// itself, not under `/api/v1` (see app/main.py's StaticFiles mount) —
  /// derived from [apiBaseUrl] rather than configured separately so the two
  /// never drift apart.
  static String get mediaBaseUrl {
    const suffix = '/api/v1';
    return apiBaseUrl.endsWith(suffix)
        ? apiBaseUrl.substring(0, apiBaseUrl.length - suffix.length)
        : apiBaseUrl;
  }

  /// Wall-clock budget for a single request. The backend's slowest customer
  /// endpoint is the dashboard aggregation, which fans out to several
  /// repositories, so this is deliberately generous.
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// True when pointing at a plaintext host. Used only to gate debug logging —
  /// never to relax TLS.
  static bool get isInsecureHost => apiBaseUrl.startsWith('http://');
}
