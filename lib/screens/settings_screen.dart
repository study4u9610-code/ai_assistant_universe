import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app.dart';
import '../models/assistant_model.dart';
import 'voice_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _backendCtrl;
  late final TextEditingController _localUrlCtrl;
  late final TextEditingController _localModelCtrl;
  late final TextEditingController _cloudUrlCtrl;
  late final TextEditingController _cloudModelCtrl;
  late final TextEditingController _picoKeyCtrl;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppStateController>();
    _backendCtrl = TextEditingController(text: state.backendUrl);
    _localUrlCtrl = TextEditingController(text: state.localBaseUrl);
    _localModelCtrl = TextEditingController(text: state.localModel);
    _cloudUrlCtrl = TextEditingController(text: state.cloudBaseUrl);
    _cloudModelCtrl = TextEditingController(text: state.cloudModel);
    _picoKeyCtrl = TextEditingController(text: state.picovoiceAccessKey);
  }

  @override
  void dispose() {
    _backendCtrl.dispose();
    _localUrlCtrl.dispose();
    _localModelCtrl.dispose();
    _cloudUrlCtrl.dispose();
    _cloudModelCtrl.dispose();
    _picoKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Wake Words', style: TextStyle(fontWeight: FontWeight.bold)),
          for (final id in AssistantId.values)
            SwitchListTile(
              title: Text('Hey ${id.name.toUpperCase()}'),
              value: state.wakeEnabled[id] ?? true,
              onChanged: (v) => state.setWakeEnabled(id, v),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _picoKeyCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Picovoice AccessKey (Local Secret)',
              border: OutlineInputBorder(),
            ),
          ),
          const Divider(height: 28),
          const Text('AI Routing Mode', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButtonFormField<AiMode>(
            value: state.aiMode,
            items: AiMode.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.name.toUpperCase())))
                .toList(),
            onChanged: (m) {
              if (m != null) state.setAiMode(m);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backendCtrl,
            decoration: const InputDecoration(
              labelText: 'FastAPI Backend URL',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Enable Local AI'),
            value: state.localEnabled,
            onChanged: state.setLocalEnabled,
          ),
          TextField(
            controller: _localUrlCtrl,
            decoration: const InputDecoration(
              labelText: 'Local OpenAI-compatible URL',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _localModelCtrl,
            decoration: const InputDecoration(
              labelText: 'Local Model Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Enable Cloud AI'),
            value: state.cloudEnabled,
            onChanged: state.setCloudEnabled,
          ),
          TextField(
            controller: _cloudUrlCtrl,
            decoration: const InputDecoration(
              labelText: 'Cloud Base URL',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _cloudModelCtrl,
            decoration: const InputDecoration(
              labelText: 'Cloud Model Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () async {
              await state.saveSettings(
                backendUrl: _backendCtrl.text.trim(),
                localUrl: _localUrlCtrl.text.trim(),
                localModel: _localModelCtrl.text.trim(),
                cloudUrl: _cloudUrlCtrl.text.trim(),
                cloudModel: _cloudModelCtrl.text.trim(),
                picovoiceKey: _picoKeyCtrl.text.trim(),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings saved')),
                );
              }
            },
            child: const Text('Save Settings'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VoiceSettingsScreen()),
              );
            },
            icon: const Icon(Icons.record_voice_over),
            label: const Text('Voice Profiles & TTS Test'),
          ),
          const Divider(height: 28),
          const Text(
            'Privacy & Android Notes: Wake-word detection runs locally. '
            'On Android 10/11 (MIUI), Autostart and unrestricted battery settings help, '
            'but OS/Force Stop can still stop background services.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
