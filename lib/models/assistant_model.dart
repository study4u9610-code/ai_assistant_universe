enum AssistantId { jarvis, spidey, ultron, nova }

enum AiMode { local, cloud, hybrid }

class VoiceProfile {
  final String? voiceId;
  final String language;
  final double pitch;
  final double rate;
  final double volume;

  const VoiceProfile({
    this.voiceId,
    required this.language,
    required this.pitch,
    required this.rate,
    required this.volume,
  });

  VoiceProfile copyWith({
    String? voiceId,
    String? language,
    double? pitch,
    double? rate,
    double? volume,
  }) {
    return VoiceProfile(
      voiceId: voiceId ?? this.voiceId,
      language: language ?? this.language,
      pitch: pitch ?? this.pitch,
      rate: rate ?? this.rate,
      volume: volume ?? this.volume,
    );
  }
}

class AssistantModel {
  final AssistantId id;
  final String name;
  final String wakeWord;
  final String keywordKey;
  final String tagline;
  final String systemPrompt;
  final VoiceProfile voiceProfile;

  const AssistantModel({
    required this.id,
    required this.name,
    required this.wakeWord,
    required this.keywordKey,
    required this.tagline,
    required this.systemPrompt,
    required this.voiceProfile,
  });

  static const List<AssistantModel> all = [
    AssistantModel(
      id: AssistantId.jarvis,
      name: 'JARVIS',
      wakeWord: 'Hey JARVIS',
      keywordKey: 'JARVIS',
      tagline: 'Calm, sophisticated, logical personal assistant',
      systemPrompt:
          'You are JARVIS, a calm, professional, intelligent assistant.',
      voiceProfile: VoiceProfile(
        language: 'en-US',
        pitch: 0.90,
        rate: 0.48,
        volume: 1.0,
      ),
    ),
    AssistantModel(
      id: AssistantId.spidey,
      name: 'SPIDEY',
      wakeWord: 'Hey SPIDEY',
      keywordKey: 'SPIDEY',
      tagline: 'Energetic, witty, friendly superhero assistant',
      systemPrompt:
          'You are SPIDEY, a lively, witty, friendly assistant.',
      voiceProfile: VoiceProfile(
        language: 'en-US',
        pitch: 1.18,
        rate: 0.58,
        volume: 1.0,
      ),
    ),
    AssistantModel(
      id: AssistantId.ultron,
      name: 'ULTRON',
      wakeWord: 'Hey ULTRON',
      keywordKey: 'ULTRON',
      tagline: 'Direct, analytical, robotic AI assistant',
      systemPrompt:
          'You are ULTRON, an analytical, direct, robotic assistant.',
      voiceProfile: VoiceProfile(
        language: 'en-US',
        pitch: 0.75,
        rate: 0.42,
        volume: 1.0,
      ),
    ),
    AssistantModel(
      id: AssistantId.nova,
      name: 'NOVA',
      wakeWord: 'Hey NOVA',
      keywordKey: 'NOVA',
      tagline: 'Modern, curious, balanced futuristic assistant',
      systemPrompt:
          'You are NOVA, a modern, intelligent, adaptable assistant.',
      voiceProfile: VoiceProfile(
        language: 'en-US',
        pitch: 1.03,
        rate: 0.52,
        volume: 1.0,
      ),
    ),
  ];

  static AssistantModel byKeyword(String keyword) {
    final upper = keyword.trim().toUpperCase();
    return all.firstWhere(
      (a) => a.keywordKey == upper,
      orElse: () => all.first,
    );
  }
}
