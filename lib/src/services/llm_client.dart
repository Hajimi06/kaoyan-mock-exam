import 'dart:convert';
import 'package:http/http.dart' as http;

class LLMException implements Exception {
  final String message;
  LLMException(this.message);
  @override
  String toString() => 'LLMException: $message';
}

abstract class LLMClient {
  Future<String> generateJson({required String systemPrompt, required String userPrompt});
}

class OpenAICompatibleClient implements LLMClient {
  final http.Client _http;
  final String endpoint;
  final String apiKey;
  final String model;
  OpenAICompatibleClient({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  @override
  Future<String> generateJson({required String systemPrompt, required String userPrompt}) async {
    final resp = await _http
        .post(
          Uri.parse('$endpoint/chat/completions'),
          headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $apiKey'},
          body: jsonEncode({
            'model': model,
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': userPrompt},
            ],
            'response_format': {'type': 'json_object'},
            'temperature': 0.7,
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (resp.statusCode != 200) throw LLMException('API ${resp.statusCode}: ${resp.body}');
    final body = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final choices = body['choices'] as List;
    if (choices.isEmpty) throw LLMException('无 choices');
    return (choices.first as Map<String, dynamic>)['message']['content'] as String;
  }
}
