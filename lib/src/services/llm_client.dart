import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'app_log.dart';

final _modelStageKey = Object();

Future<T> trackModelStage<T>(
  ModelRequestStage stage,
  Future<T> Function() request,
) => runZoned(request, zoneValues: {_modelStageKey: stage});

class LLMException implements Exception {
  final String message;
  LLMException(this.message);
  @override
  String toString() => 'LLMException: $message';
}

abstract class LLMClient {
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  });
}

abstract class VisionLLMClient implements LLMClient {
  bool get supportsVision;
  Future<String> generateJsonWithImage({
    required String systemPrompt,
    required String userPrompt,
    required Uint8List image,
  });
}

class OpenAICompatibleClient implements VisionLLMClient {
  final http.Client _http;
  final String endpoint;
  final String apiKey;
  final String model;
  final Duration requestTimeout;
  @override
  final bool supportsVision;
  OpenAICompatibleClient({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    this.supportsVision = false,
    this.requestTimeout = const Duration(seconds: 90),
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  @override
  Future<String> generateJson({
    required String systemPrompt,
    required String userPrompt,
  }) => _request(systemPrompt, userPrompt);

  @override
  Future<String> generateJsonWithImage({
    required String systemPrompt,
    required String userPrompt,
    required Uint8List image,
  }) {
    if (!supportsVision) throw LLMException('请先在全局设置确认模型支持图片输入');
    return _request(systemPrompt, [
      {'type': 'text', 'text': userPrompt},
      {
        'type': 'image_url',
        'image_url': {'url': 'data:image/png;base64,${base64Encode(image)}'},
      },
    ]);
  }

  Future<String> _request(String systemPrompt, dynamic userContent) async {
    final timer = Stopwatch()..start();
    int? status;
    Object? failure;
    StackTrace? trace;
    int? inputTokens, outputTokens, totalTokens;
    int? tokenCount(Object? value) => value is int && value >= 0 ? value : null;
    try {
      final resp = await _http
          .post(
            Uri.parse(
              '${endpoint.replaceAll(RegExp(r'/+$'), '')}/chat/completions',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userContent},
              ],
              'response_format': {'type': 'json_object'},
              'temperature': .7,
            }),
          )
          .timeout(requestTimeout);
      status = resp.statusCode;
      if (status != 200) {
        throw LLMException('API ${resp.statusCode}: ${resp.body}');
      }
      final body =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      if (body['usage'] case final Map<String, dynamic> usage) {
        inputTokens = tokenCount(usage['prompt_tokens']);
        outputTokens = tokenCount(usage['completion_tokens']);
        totalTokens = tokenCount(usage['total_tokens']);
        if (totalTokens == null &&
            inputTokens != null &&
            outputTokens != null) {
          totalTokens = inputTokens + outputTokens;
        }
      }
      final choices = body['choices'] as List;
      if (choices.isEmpty) throw LLMException('无 choices');
      return (choices.first as Map<String, dynamic>)['message']['content']
          as String;
    } catch (error, stack) {
      failure = error;
      trace = stack;
      rethrow;
    } finally {
      AppLog.record(
        AppLogEvent.modelRequest,
        level: failure == null ? AppLogLevel.info : AppLogLevel.error,
        error: failure,
        stack: trace,
        durationMs: timer.elapsedMilliseconds,
        statusCode: status,
        modelStage: Zone.current[_modelStageKey] as ModelRequestStage?,
        inputTokens: inputTokens,
        outputTokens: outputTokens,
        totalTokens: totalTokens,
      );
    }
  }
}
