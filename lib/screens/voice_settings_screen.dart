import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app.dart';

class VoiceSettingsScreen extends StatelessWidget {
  const VoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateController>();
    final assistant = state.activeAssistant;
    final profile = state.voiceProfiles[assistant.id] ?? assistant.voiceProfile;
    final voices = state.availableVoices;

    return Scaffold(
      appBar: AppBar(title: Text('${assistant.name} Voice Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: voices.any((v) => v['name'] == profile.voiceId)
                ? profile.voiceId
                : null,
            decoration: const InputDecoration(
              labelText: 'Android TTS Voice (Dynamic)',
              border: OutlineInputBorder(),
            ),
            items: voices
                .map(
                  (v) => DropdownMenuItem<String>(
                    value: v['name'],
                    child: Text(
                      '${v['name']} (${v['locale'] ?? ''})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => state.updateVoiceProfile(
              assistant.id,
              profile.copyWith(voiceId: val),
            ),
          ),
          const SizedBox(height: 18),
          Text('Pitch: ${profile.pitch.toStringAsFixed(2)}'),
          Slider(
            min: 0.5,
            max: 2.0,
            value: profile.pitch,
            onChanged: (v) => state.updateVoiceProfile(
              assistant.id,
              profile.copyWith(pitch: v),
            ),
          ),
          Text('Rate: ${profile.rate.toStringAsFixed(2)}'),
          Slider(
            min: 0.1,
            max: 1.0,
            value: profile.rate,
            onChanged: (v) => state.updateVoiceProfile(
              assistant.id,
              profile.copyWith(rate: v),
            ),
          ),
          Text('Volume: ${profile.volume.toStringAsFixed(2)}'),
          Slider(
            min: 0.0,
            max: 1.0,
            value: profile.volume,
            onChanged: (v) => state.updateVoiceProfile(
              assistant.id,
              profile.copyWith(volume: v),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => state.speakText(
              'Testing ${assistant.name} voice profile.',
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Test Voice'),
          ),
        ],
      ),
    );
  }
}
