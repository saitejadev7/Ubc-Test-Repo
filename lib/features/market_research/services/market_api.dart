import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/config.dart';
import '../models/chat.dart';

class TimeoutCustomException implements Exception {
  final String message;
  TimeoutCustomException(this.message);
  @override
  String toString() => message;
}

class NetworkCustomException implements Exception {
  final String message;
  NetworkCustomException(this.message);
  @override
  String toString() => message;
}

class ServerCustomException implements Exception {
  final String message;
  ServerCustomException(this.message);
  @override
  String toString() => message;
}

class MarketApiService {
  static Future<ResearchResponse> sendMarketResearchQuery(
    ResearchRequest payload,
  ) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/market-research');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload.toJson()),
          )
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return ResearchResponse.fromJson(data);
      } else {
        String errorDetail = 'Server error occurred (${response.statusCode})';
        try {
          final errorData = json.decode(utf8.decode(response.bodyBytes));
          if (errorData is Map) {
            errorDetail = errorData['detail'] ?? errorData['message'] ?? errorDetail;
          }
        } catch (_) {}
        throw ServerCustomException(errorDetail);
      }
    } on TimeoutException {
      throw TimeoutCustomException(
        'Analysis timed out. The server is still processing heavy research data.',
      );
    } on SocketException catch (e) {
      throw NetworkCustomException(
        'Failed to connect to server at ${AppConfig.apiBaseUrl}. Check Wi-Fi connection and backend status. ($e)',
      );
    } on http.ClientException catch (e) {
      throw NetworkCustomException(
        'Failed to connect to server at ${AppConfig.apiBaseUrl}. Check Wi-Fi connection and backend status. ($e)',
      );
    } catch (e) {
      if (e is TimeoutCustomException ||
          e is NetworkCustomException ||
          e is ServerCustomException) {
        rethrow;
      }
      throw ServerCustomException(e.toString());
    }
  }

  static Future<bool> checkServerHealth() async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/api/health');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
