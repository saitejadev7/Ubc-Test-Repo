/// Response from the `/api/generate` endpoint after Excel generation.
class GenerateResponse {
  final bool success;
  final String downloadUrl;

  const GenerateResponse({
    required this.success,
    required this.downloadUrl,
  });

  factory GenerateResponse.fromJson(Map<String, dynamic> json) {
    return GenerateResponse(
      success: json['success'] as bool? ?? false,
      downloadUrl: json['download_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'download_url': downloadUrl,
    };
  }

  GenerateResponse copyWith({
    bool? success,
    String? downloadUrl,
  }) {
    return GenerateResponse(
      success: success ?? this.success,
      downloadUrl: downloadUrl ?? this.downloadUrl,
    );
  }

  @override
  String toString() =>
      'GenerateResponse(success: $success, downloadUrl: $downloadUrl)';
}
