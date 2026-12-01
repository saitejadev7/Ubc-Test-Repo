/// Represents an error response from the backend API.
class ApiError {
  final String error;

  const ApiError({
    required this.error,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      error: json['error'] as String? ?? 'Unknown error',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'error': error,
    };
  }

  ApiError copyWith({
    String? error,
  }) {
    return ApiError(
      error: error ?? this.error,
    );
  }

  @override
  String toString() => 'ApiError(error: $error)';
}
