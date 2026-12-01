enum MessageRole { user, assistant }
enum MessageState { loading, done, error }

class ChatMessage {
  final String id;
  final MessageRole role;
  final String text;
  final MessageState state;
  final String? error;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.state = MessageState.done,
    this.error,
  });

  ChatMessage copyWith({
    String? text,
    MessageState? state,
    String? error,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      text: text ?? this.text,
      state: state ?? this.state,
      error: error ?? this.error,
    );
  }
}