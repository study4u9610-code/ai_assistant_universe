import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app.dart';
import '../models/assistant_model.dart';
import '../themes/assistant_themes.dart';
import '../widgets/assistant_card.dart';
import '../widgets/microphone_control.dart';
import '../widgets/status_panel.dart';
import '../widgets/voice_visualizer.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateController>();
    final assistant = state.activeAssistant;
    final palette = AssistantThemes.forAssistant(assistant.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI ASSISTANT UNIVERSE'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                assistant.name,
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                assistant.tagline,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              VoiceVisualizer(
                state: state.visualizerState,
                primary: palette.primary,
                accent: palette.accent,
                label: state.statusMessage,
              ),
              const Spacer(),
              SizedBox(
                height: 86,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AssistantModel.all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = AssistantModel.all[index];
                    return AssistantCard(
                      assistant: item,
                      selected: item.id == assistant.id,
                      onTap: () => state.selectAssistant(item.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              StatusPanel(
                backendOnline: state.backendOnline,
                localEnabled: state.localEnabled,
                cloudEnabled: state.cloudEnabled,
                wakeServiceRunning: state.wakeServiceRunning,
                mode: state.aiMode,
                accent: palette.accent,
              ),
              const SizedBox(height: 14),
              MicrophoneControl(
                isRunning: state.wakeServiceRunning,
                primary: palette.primary,
                accent: palette.accent,
                onToggle: state.toggleWakeService,
                onOpenChat: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
