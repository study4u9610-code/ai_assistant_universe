import 'package:flutter_tts/flutter_tts.dart';
import '../models/assistant_model.dart';

class AssistantVoiceService {
  final FlutterTts _tts = FlutterTts();
  List<dynamic> availableVoices = [];

  Future<void> init() async {
    await _tts.awaitSpeakCompletion(true);
    try {
      final raw = await _tts.getVoices;
      if (raw is List) {
        availableVoices = raw
            .whereType()
            .map((m) => m.map((k, v) => MapEntry(k.toString(), v.toString())))
            .toList();
      }
    } catch (_) {
      availableVoices = [];
    }
  }

  Future<void> applyProfile(VoiceProfile profile) async {
    try {
      await _tts.setLanguage(profile.language);
    } catch (_) {
      await _tts.setLanguage('en-US');
    }

    if (profile.voiceId != null && profile.voiceId!.isNotEmpty) {
      final match = availableVoices.firstWhere(
        (v) => v['name'] == profile.voiceId,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        try {
          await _tts.setVoice({
            'name': match['name'] ?? '',
            'locale': match['locale'] ?? profile.language,
          });
        } catch (_) {}
      }
    }

    await _tts.setPitch(profile.pitch.clamp(0.5, 2.0));
    await _tts.setSpeechRate(profile.rate.clamp(0.1, 1.0));
    await _tts.setVolume(profile.volume.clamp(0.0, 1.0));
  }

  Future<void> speak(String text, VoiceProfile profile) async {
    if (text.trim().isEmpty) return;
    await applyProfile(profile);
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
