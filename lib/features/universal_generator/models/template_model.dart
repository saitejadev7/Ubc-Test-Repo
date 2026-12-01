/// Represents an Excel template available on the backend.
class TemplateModel {
  final String filename;
  final String displayName;
  final List<String> headers;

  const TemplateModel({
    required this.filename,
    required this.displayName,
    required this.headers,
  });

  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    return TemplateModel(
      filename: json['filename'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      headers: (json['headers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'display_name': displayName,
      'headers': headers,
    };
  }

  TemplateModel copyWith({
    String? filename,
    String? displayName,
    List<String>? headers,
  }) {
    return TemplateModel(
      filename: filename ?? this.filename,
      displayName: displayName ?? this.displayName,
      headers: headers ?? this.headers,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateModel &&
          runtimeType == other.runtimeType &&
          filename == other.filename;

  @override
  int get hashCode => filename.hashCode;

  @override
  String toString() =>
      'TemplateModel(filename: $filename, displayName: $displayName, '
      'headers: ${headers.length} cols)';
}
