class AppConfig {
  static const String appName = 'AI Assistant Universe';
  static const String version = '2.0.0';

  // Change this to your PC/server IP when testing on Redmi Note 8 over Wi-Fi
  static const String defaultBackendUrl = 'http://192.168.1.10:8000';

  static const String defaultLocalBaseUrl = 'http://127.0.0.1:11434/v1';
  static const String defaultLocalModel = 'qwen2.5:7b';

  static const String defaultCloudBaseUrl = 'https://api.openai.com/v1';
  static const String defaultCloudModel = 'gpt-4o-mini';

  static const String methodChannelName = 'com.aiuniverse.app/wake_word_methods';
  static const String eventChannelName = 'com.aiuniverse.app/wake_word_events';
}
