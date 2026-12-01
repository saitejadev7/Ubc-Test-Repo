class Message {
  final String role; // 'user' | 'assistant'
  final String content;

  Message({
    required this.role,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
  };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    role: json['role'] as String? ?? 'user',
    content: json['content'] as String? ?? '',
  );
}

class ResearchRequest {
  final String prompt;
  final List<Message> chatHistory;
  final bool webSearch;

  ResearchRequest({
    required this.prompt,
    required this.chatHistory,
    required this.webSearch,
  });

  Map<String, dynamic> toJson() => {
    'prompt': prompt,
    'chat_history': chatHistory.map((m) => m.toJson()).toList(),
    'web_search': webSearch,
  };
}

class ResearchResponse {
  final String rawResponse;
  final String cleanedResponse;

  ResearchResponse({
    required this.rawResponse,
    required this.cleanedResponse,
  });

  factory ResearchResponse.fromJson(Map<String, dynamic> json) => ResearchResponse(
    rawResponse: json['raw_response'] as String? ?? '',
    cleanedResponse: json['cleaned_response'] as String? ?? '',
  );
}

class TrendDataPoint {
  final double value;
  final String label;

  TrendDataPoint({
    required this.value,
    required this.label,
  });
}

class ParsedTrendResult {
  final String beforeText;
  final String afterText;
  final bool hasTrend;
  final String? keyword;
  final dynamic average;
  final dynamic peak;
  final List<TrendDataPoint>? chartData;

  ParsedTrendResult({
    required this.beforeText,
    required this.afterText,
    required this.hasTrend,
    this.keyword,
    this.average,
    this.peak,
    this.chartData,
  });
}
