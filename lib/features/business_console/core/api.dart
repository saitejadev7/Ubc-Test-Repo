import '../../../core/config/backend_url.dart';

/// Shared backend base URL for Business Console F1-F4 features.
/// Rewrites localhost -> Codespaces HTTPS proxy on port 8004, or 10.0.2.2 on Android.
String get apiBase {
  const configured = String.fromEnvironment('API_BASE_URL');
  return resolveBackendUrl(8004, override: configured);
}

/// Response shape of POST /analyze.
class AnalysisResult {
  AnalysisResult({
    required this.analysisShort,
    required this.analysisDetailed,
    required this.positives,
    required this.negatives,
    required this.nextSteps,
  });

  final String analysisShort;
  final String analysisDetailed;
  final List<String> positives;
  final List<String> negatives;
  final List<String> nextSteps;

  static List<String> _list(dynamic v) =>
      (v as List?)?.map((e) => e.toString()).toList() ?? <String>[];

  factory AnalysisResult.fromJson(Map<String, dynamic> j) => AnalysisResult(
        analysisShort: (j['analysis_short'] ?? '').toString(),
        analysisDetailed: (j['analysis_detailed'] ?? '').toString(),
        positives: _list(j['positives']),
        negatives: _list(j['negatives']),
        nextSteps: _list(j['next_steps']),
      );
}
