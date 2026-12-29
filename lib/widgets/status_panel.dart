import 'package:flutter/material.dart';
import '../models/assistant_model.dart';

class StatusPanel extends StatelessWidget {
  final bool backendOnline;
  final bool localEnabled;
  final bool cloudEnabled;
  final bool wakeServiceRunning;
  final AiMode mode;
  final Color accent;

  const StatusPanel({
    super.key,
    required this.backendOnline,
    required this.localEnabled,
    required this.cloudEnabled,
    required this.wakeServiceRunning,
    required this.mode,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SYSTEM STATUS',
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text('Backend: ${backendOnline ? "Online" : "Offline"}'),
          Text('Mode: ${mode.name.toUpperCase()}'),
          Text('Local AI: ${localEnabled ? "Enabled" : "Disabled"}'),
          Text('Cloud AI: ${cloudEnabled ? "Enabled" : "Disabled"}'),
          Text('Wake Service: ${wakeServiceRunning ? "Active" : "Stopped"}'),
        ],
      ),
    );
  }
}
