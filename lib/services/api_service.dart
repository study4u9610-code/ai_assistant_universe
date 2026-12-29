import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/assistant_model.dart';
import '../models/chat_message.dart';

class ApiResponseResult {
  final String reply;
  final String source;
  final String? warning;

  ApiResponseResult({
    required this.reply,
    required this.source,
    this.warning,
  });
}

class ApiService {

  // Remove extra slashes from backend URL
  String _normalize(String url) {
    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  // Check backend health
  Future<bool> checkHealth(String backendUrl) async {
    final uri = Uri.parse('${_normalize(backendUrl)}/health');

    try {
      final resp = await http
          .get(uri)
          .timeout(const Duration(seconds: 6));

      if (resp.statusCode != 200) {
        return false;
      }

      final data = jsonDecode(resp.body) as Map<String, dynamic>;

      return data['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  // Send chat message
  Future<ApiResponseResult> sendChat({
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
  }) async {

    final uri = Uri.parse('${_normalize(backendUrl)}/chat');

    final body = {
      'assistant_id': assistantId.name.toUpperCase(),
      'message': message,
      'mode': mode.name,
      'history': history.map((m) => m.toHistoryJson()).toList(),

      'local_config': {
        'enabled': localEnabled,
        'base_url': localBaseUrl,
        'model': localModel,
        'timeout_seconds': 25.0,
      },

      'cloud_config': {
        'enabled': cloudEnabled,
        'provider': 'openai_compatible',
        'base_url': cloudBaseUrl,
        'model': cloudModel,
        if (cloudApiKey != null && cloudApiKey.isNotEmpty)
          'api_key': cloudApiKey,
        'timeout_seconds': 30.0,
      },
    };

    final resp = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 35));

    if (resp.statusCode != 200) {
      String detail = 'Backend error (${resp.statusCode})';

      try {
        final err = jsonDecode(resp.body) as Map<String, dynamic>;

        if (err['detail'] != null) {
          detail = err['detail'].toString();
        }
      } catch (_) {}

      throw Exception(detail);
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;

    return ApiResponseResult(
      reply: (data['reply'] ?? '').toString(),
      source: (data['source'] ?? 'local').toString(),
      warning: data['warning']?.toString(),
    );
  }

  // Test local or cloud AI endpoint
  Future<Map<String, dynamic>> testEndpoint({
    required String backendUrl,
    required bool isCloud,
    required String baseUrl,
    required String model,
    String? apiKey,
  }) async {

    final path = isCloud
        ? '/settings/test-cloud'
        : '/settings/test-local';

    final uri = Uri.parse('${_normalize(backendUrl)}$path');

    final resp = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'base_url': baseUrl,
            'model': model,
            if (apiKey != null && apiKey.isNotEmpty)
              'api_key': apiKey,
          }),
        )
        .timeout(const Duration(seconds: 35));

    if (resp.statusCode != 200) {
      String detail = 'Endpoint test failed (${resp.statusCode})';

      try {
        final err = jsonDecode(resp.body) as Map<String, dynamic>;

        if (err['detail'] != null) {
          detail = err['detail'].toString();
        }
      } catch (_) {}

      throw Exception(detail);
    }

    final data = jsonDecode(resp.body);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw const FormatException(
      'Invalid response received from backend',
    );
  }
}

