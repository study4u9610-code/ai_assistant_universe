import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app.dart';
import '../themes/assistant_themes.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateController>();
    final assistant = state.activeAssistant;
    final palette = AssistantThemes.forAssistant(assistant.id);
    final messages = state.currentHistory;

    return Scaffold(
      appBar: AppBar(
        title: Text('${assistant.name} Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            tooltip: 'Test Voice',
            onPressed: () => state.speakText(
              'Hello, ${assistant.name} is ready.',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg.role == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: isUser
                          ? palette.primary.withValues(alpha: 0.35)
                          : palette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isUser
                            ? palette.accent.withValues(alpha: 0.5)
                            : Colors.white12,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(msg.content),
                        if (!isUser && msg.source != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Source: ${msg.source}',
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.accent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(state),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.send, color: palette.accent),
                  onPressed: () => _send(state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _send(AppStateController state) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    state.sendMessage(text);
  }
}
