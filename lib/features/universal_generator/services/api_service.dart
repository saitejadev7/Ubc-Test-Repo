import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/api_error.dart';
import '../models/generate_response.dart';
import '../models/template_model.dart';
import '../models/upload_response.dart';
import '../widgets/upload_zone.dart';
import '../../../core/config/backend_url.dart';

/// Centralized HTTP client for communicating with the Flask backend.
///
/// All methods use async/await, validate HTTP status codes,
/// and return strongly-typed model objects.
class ApiService {
  /// Singleton instance.
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _urlOverride = String.fromEnvironment('EXCEL_GEN_API_URL');

  /// Base URL of the Flask backend.
  static String get baseUrl => resolveBackendUrl(5000, override: _urlOverride);


  // ──────────────────────────────────────────────
  // GET /api/templates
  // ──────────────────────────────────────────────

  /// Fetches the list of available Excel templates from the backend.
  ///
  /// Returns a typed list of [TemplateModel].
  /// Throws [ApiException] on non-200 responses.
  Future<List<TemplateModel>> getTemplates() async {

    print("\n\n Retrieving templates from backend. "); 

    final uri = Uri.parse('$baseUrl/api/templates');
    print("Use uri: $uri"); 

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body) as List<dynamic>;
      print("\n\nJson List in front by backend: $jsonList \n\n"); 
      return jsonList
          .map((item) => TemplateModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractError(response),
    );
  }

  // ──────────────────────────────────────────────
  // POST /api/upload
  // ──────────────────────────────────────────────

  /// Uploads one or more PDF files to the backend.
  ///
  /// [files] — list of [PdfFileEntry] containing file bytes.
  /// Returns an [UploadResponse] with the `session_id`.
  /// Throws [ApiException] on non-200 responses.
  Future<UploadResponse> uploadFiles(List<PdfFileEntry> files) async {
    final uri = Uri.parse('$baseUrl/api/upload');
    final request = http.MultipartRequest('POST', uri);

    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'files',
          file.bytes,
          filename: file.name,
          contentType: MediaType('application', 'pdf'),
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return UploadResponse.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractError(response),
    );
  }

  // ──────────────────────────────────────────────
  // POST /api/generate
  // ──────────────────────────────────────────────

  /// Triggers AI extraction and Excel generation on the backend.
  ///
  /// [sessionId] — from the upload step.
  /// [templateFilenames] — list of template filenames to populate.
  /// Returns a [GenerateResponse] with the download URL.
  /// Throws [ApiException] on non-200 responses.
  Future<GenerateResponse> generateReport({
    required String sessionId,
    required List<String> templateFilenames,
  }) async {
    print("\n\n Generating report"); 

    final uri = Uri.parse('$baseUrl/api/generate');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'session_id': sessionId,
        'templates': templateFilenames,
      }),
    );

    print("Got response"); 
    

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      print("body contents: $data\n\n"); 
      return GenerateResponse.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractError(response),
    );
  }

  // ──────────────────────────────────────────────
  // GET /api/download/<filename>
  // ──────────────────────────────────────────────

  /// Returns the full download URL for a generated Excel file.
  String getDownloadUrl(String relativePath) {
    print("\n\nGeting download URL"); 
    print("relative path: $relativePath"); 
    // The backend returns paths like "/api/download/report_abc.xlsx"
    if (relativePath.startsWith('http')) return relativePath;
    return '$baseUrl$relativePath';
  }

  // ──────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────

  /// Extracts an error message from a non-200 response body.
  String _extractError(http.Response response) {
    try {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return ApiError.fromJson(data).error;
    } catch (_) {
      return 'Request failed with status ${response.statusCode}';
    }
  }
}

/// Exception thrown by [ApiService] on non-200 HTTP responses.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}
