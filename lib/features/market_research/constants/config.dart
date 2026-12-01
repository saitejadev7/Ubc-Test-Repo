import '../../../core/config/backend_url.dart';

class AppConfig {
  static const String _urlOverride = String.fromEnvironment('MARKET_RESEARCH_API_URL');

  static String get apiBaseUrl => resolveBackendUrl(8002, override: _urlOverride);

  static const int requestTimeoutMs = 300000;
  static const Duration requestTimeout = Duration(milliseconds: requestTimeoutMs);
}
