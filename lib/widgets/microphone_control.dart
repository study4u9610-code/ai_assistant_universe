import 'package:flutter/material.dart';

class MicrophoneControl extends StatelessWidget {
  final bool isRunning;
  final Color primary;
  final Color accent;
  final VoidCallback onToggle;
  final VoidCallback onOpenChat;

  const MicrophoneControl({
    super.key,
    required this.isRunning,
    required this.primary,
    required this.accent,
    required this.onToggle,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onToggle,
            style: ElevatedButton.styleFrom(
              backgroundColor: isRunning ? Colors.redAccent : primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: Icon(isRunning ? Icons.stop : Icons.mic),
            label: Text(isRunning ? 'Stop Wake Word' : 'Start Wake Word'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onOpenChat,
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Open Chat'),
          ),
        ),
      ],
    );
  }
}
