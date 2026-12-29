import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'models/assistant_model.dart';
import 'models/chat_message.dart';
import 'screens/home_screen.dart';
import 'services/ai_router.dart';
import 'services/api_service.dart';
import 'services/assistant_voice.dart';
import 'services/wake_settings.dart';
import 'services/wake_word_bridge.dart';
import 'themes/assistant_themes.dart';
import 'widgets/voice_visualizer.dart';

class AppStateController extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  late final AiRouter _router = AiRouter(_apiService);
  final AssistantVoiceService _voice = AssistantVoiceService();
  final WakeWordBridge _wakeBridge = WakeWordBridge();
  final WakeSettingsStore _store = WakeSettingsStore();

  AssistantId _activeId = AssistantId.jarvis;
  AiMode _aiMode = AiMode.hybrid;
  AiMode get aiMode => _aiMode;

  String backendUrl = AppConfig.defaultBackendUrl;
  bool backendOnline = false;

  bool localEnabled = true;
  String localBaseUrl = AppConfig.defaultLocalBaseUrl;
  String localModel = AppConfig.defaultLocalModel;

  bool cloudEnabled = false;
  String cloudBaseUrl = AppConfig.defaultCloudBaseUrl;
  String cloudModel = AppConfig.defaultCloudModel;

  String picovoiceAccessKey = '';
  bool wakeServiceRunning = false;
  VisualizerState visualizerState = VisualizerState.idle;
  String statusMessage = 'Idle';

  final Map<AssistantId, bool> wakeEnabled = {
    AssistantId.jarvis: true,
    AssistantId.spidey: true,
    AssistantId.ultron: true,
    AssistantId.nova: true,
  };

  final Map<AssistantId, VoiceProfile> voiceProfiles = {
    for (final a in AssistantModel.all) a.id: a.voiceProfile,
  };

  final Map<AssistantId, List<ChatMessage>> histories = {
    AssistantId.jarvis: [],
    AssistantId.spidey: [],
    AssistantId.ultron: [],
    AssistantId.nova: [],
  };

  StreamSubscription<String>? _wakeSub;

  AssistantModel get activeAssistant => AssistantModel.all.firstWhere(
        (a) => a.id == _activeId,
        orElse: () => AssistantModel.all.first,
      );

  List<ChatMessage> get currentHistory => histories[_activeId] ?? const [];

  List<dynamic> get availableVoices => _voice.availableVoices;

  Future<void> init() async {
    await _voice.init();
    backendUrl = await _store.getString(
      WakeSettingsStore.kBackendUrl,
      AppConfig.defaultBackendUrl,
    );
    final modeStr = await _store.getString(WakeSettingsStore.kMode, 'hybrid');
    _aiMode = AiMode.values.firstWhere(
      (m) => m.name == modeStr,
      orElse: () => AiMode.hybrid,
    );
    localEnabled = await _store.getBool(WakeSettingsStore.kLocalEnabled, true);
    localBaseUrl = await _store.getString(
      WakeSettingsStore.kLocalUrl,
      AppConfig.defaultLocalBaseUrl,
    );
    localModel = await _store.getString(
      WakeSettingsStore.kLocalModel,
      AppConfig.defaultLocalModel,
    );
    cloudEnabled = await _store.getBool(WakeSettingsStore.kCloudEnabled, false);
    cloudBaseUrl = await _store.getString(
      WakeSettingsStore.kCloudUrl,
      AppConfig.defaultCloudBaseUrl,
    );
    cloudModel = await _store.getString(
      WakeSettingsStore.kCloudModel,
      AppConfig.defaultCloudModel,
    );
    picovoiceAccessKey =
        await _store.getString(WakeSettingsStore.kPicovoiceKey, '');

    for (final id in AssistantId.values) {
      wakeEnabled[id] = await _store.isWakeEnabled(id);
    }

    await _voice.applyProfile(voiceProfiles[_activeId]!);
    wakeServiceRunning = await _wakeBridge.isServiceRunning();
    backendOnline = await _apiService.checkHealth(backendUrl);

    _wakeSub = _wakeBridge.eventStream.listen(_handleWakeEvent);
    notifyListeners();
  }

  void _handleWakeEvent(String event) {
    if (event.startsWith('WAKE:')) {
      final keyword = event.replaceFirst('WAKE:', '').trim();
      final matched = AssistantModel.byKeyword(keyword);
      selectAssistant(matched.id);
      visualizerState = VisualizerState.wakeDetected;
      statusMessage = 'Wake word: ${matched.wakeWord}';
      notifyListeners();
    } else if (event.startsWith('STATUS:LISTENING_READY')) {
      wakeServiceRunning = true;
      visualizerState = VisualizerState.listening;
      statusMessage = 'Listening';
      notifyListeners();
    } else if (event.startsWith('STATUS:STOPPED')) {
      wakeServiceRunning = false;
      visualizerState = VisualizerState.idle;
      statusMessage = 'Idle';
      notifyListeners();
    } else if (event.startsWith('ERROR:')) {
      visualizerState = VisualizerState.error;
      statusMessage = event.replaceFirst('ERROR:', 'Error: ');
      notifyListeners();
    }
  }

  Future<void> selectAssistant(AssistantId id) async {
    _activeId = id;
    await _voice.applyProfile(voiceProfiles[id]!);
    notifyListeners();
  }

  void setAiMode(AiMode mode) {
    _aiMode = mode;
    _store.setString(WakeSettingsStore.kMode, mode.name);
    notifyListeners();
  }

  void setLocalEnabled(bool val) {
    localEnabled = val;
    _store.setBool(WakeSettingsStore.kLocalEnabled, val);
    notifyListeners();
  }

  void setCloudEnabled(bool val) {
    cloudEnabled = val;
    _store.setBool(WakeSettingsStore.kCloudEnabled, val);
    notifyListeners();
  }

  Future<void> setWakeEnabled(AssistantId id, bool enabled) async {
    wakeEnabled[id] = enabled;
    await _store.setWakeEnabled(id, enabled);
    notifyListeners();
  }

  Future<void> updateVoiceProfile(AssistantId id, VoiceProfile profile) async {
    voiceProfiles[id] = profile;
    if (_activeId == id) {
      await _voice.applyProfile(profile);
    }
    notifyListeners();
  }

  Future<void> speakText(String text) async {
    visualizerState = VisualizerState.speaking;
    statusMessage = 'Speaking';
    notifyListeners();
    try {
      await _voice.speak(text, voiceProfiles[_activeId]!);
    } finally {
      visualizerState =
          wakeServiceRunning ? VisualizerState.listening : VisualizerState.idle;
      statusMessage = wakeServiceRunning ? 'Listening' : 'Idle';
      notifyListeners();
    }
  }

  Future<void> saveSettings({
    required String backendUrl,
    required String localUrl,
    required String localModel,
    required String cloudUrl,
    required String cloudModel,
    required String picovoiceKey,
  }) async {
    this.backendUrl = backendUrl;
    localBaseUrl = localUrl;
    this.localModel = localModel;
    cloudBaseUrl = cloudUrl;
    this.cloudModel = cloudModel;
    picovoiceAccessKey = picovoiceKey;

    await _store.setString(WakeSettingsStore.kBackendUrl, backendUrl);
    await _store.setString(WakeSettingsStore.kLocalUrl, localUrl);
    await _store.setString(WakeSettingsStore.kLocalModel, localModel);
    await _store.setString(WakeSettingsStore.kCloudUrl, cloudUrl);
    await _store.setString(WakeSettingsStore.kCloudModel, cloudModel);
    await _store.setString(WakeSettingsStore.kPicovoiceKey, picovoiceKey);

    backendOnline = await _apiService.checkHealth(backendUrl);
    notifyListeners();
  }

  Future<void> toggleWakeService() async {
    if (wakeServiceRunning) {
      await _wakeBridge.stopService();
      wakeServiceRunning = false;
      visualizerState = VisualizerState.idle;
      statusMessage = 'Stopped';
      notifyListeners();
      return;
    }

    final hasPerm = await _wakeBridge.hasMicPermission();
    if (!hasPerm) {
      await _wakeBridge.requestMicPermission();
      visualizerState = VisualizerState.error;
      statusMessage = 'Grant microphone permission';
      notifyListeners();
      return;
    }

    final enabledKeywords = AssistantId.values
        .where((id) => wakeEnabled[id] == true)
        .map((id) => id.name.toUpperCase())
        .toList();

    try {
      await _wakeBridge.startService(
        accessKey: picovoiceAccessKey,
        enabledKeywords: enabledKeywords,
      );
      wakeServiceRunning = true;
      visualizerState = VisualizerState.listening;
      statusMessage = 'Listening';
    } catch (e) {
      visualizerState = VisualizerState.error;
      statusMessage = 'Wake service error: $e';
    }
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final list = histories[_activeId]!;
    list.add(ChatMessage(role: 'user', content: text));
    visualizerState = VisualizerState.thinking;
    statusMessage = 'Thinking';
    notifyListeners();

    try {
      final result = await _router.routeMessage(
        backendUrl: backendUrl,
        assistantId: _activeId,
        message: text,
        mode: _aiMode,
        history: list,
        localEnabled: localEnabled,
        localBaseUrl: localBaseUrl,
        localModel: localModel,
        cloudEnabled: cloudEnabled,
        cloudBaseUrl: cloudBaseUrl,
        cloudModel: cloudModel,
      );
      list.add(
        ChatMessage(
          role: 'assistant',
          content: result.reply,
          source: result.source,
        ),
      );
      visualizerState = VisualizerState.idle;
      statusMessage = 'Ready (${result.source})';
      notifyListeners();
      await speakText(result.reply);
    } catch (e) {
      list.add(
        ChatMessage(
          role: 'assistant',
          content: 'Error: $e',
          source: 'error',
        ),
      );
      visualizerState = VisualizerState.error;
      statusMessage = 'Backend / AI error';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _wakeSub?.cancel();
    super.dispose();
  }
}

class AiAssistantUniverseApp extends StatelessWidget {
  const AiAssistantUniverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateController>();
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AssistantThemes.buildTheme(state.activeAssistant.id),
      home: const HomeScreen(),
    );
  }
}
