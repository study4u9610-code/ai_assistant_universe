import '../models/assistant_model.dart';
import '../models/chat_message.dart';
import 'api_service.dart';

class AiRouter {
  final ApiService _apiService;

  AiRouter(this._apiService);

  Future<ApiResponseResult> routeMessage({
    required String backendUrl,
    required AssistantId assistantId,
    required String message,
    required AiMode mode,
    required List<ChatMessage> history,
    required bool localEnabled,
    required String localBaseUrl,
    required String localModel,
    required bool cloudEnabled,
    required String cloudBaseUrl,
    required String cloudModel,
    String? cloudApiKey,
  }) {
    return _apiService.sendChat(
      backendUrl: backendUrl,
      assistantId: assistantId,
      message: message,
      mode: mode,
      history: history,
      localEnabled: localEnabled,
      localBaseUrl: localBaseUrl,
      localModel: localModel,
      cloudEnabled: cloudEnabled,
      cloudBaseUrl: cloudBaseUrl,
      cloudModel: cloudModel,
      cloudApiKey: cloudApiKey,
    );
  }
}
