class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final String? source; // 'local' or 'cloud'
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    this.source,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, String> toHistoryJson() => {
        'role': role,
        'content': content,
      };
}
