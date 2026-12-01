/// Response from the `/api/upload` endpoint after uploading PDF files.
class UploadResponse {
  final String sessionId;
  final List<String> files;
  final int count;

  const UploadResponse({
    required this.sessionId,
    required this.files,
    required this.count,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    return UploadResponse(
      sessionId: json['session_id'] as String? ?? '',
      files: (json['files'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      count: json['count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'files': files,
      'count': count,
    };
  }

  UploadResponse copyWith({
    String? sessionId,
    List<String>? files,
    int? count,
  }) {
    return UploadResponse(
      sessionId: sessionId ?? this.sessionId,
      files: files ?? this.files,
      count: count ?? this.count,
    );
  }

  @override
  String toString() =>
      'UploadResponse(sessionId: $sessionId, count: $count, files: $files)';
}
