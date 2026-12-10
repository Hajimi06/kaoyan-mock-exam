import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'app_log.dart';

abstract class ImageGenerationClient {
  Future<Uint8List> generateImage(String prompt);
}

class OpenAIImageClient implements ImageGenerationClient {
  final String endpoint, apiKey, model;
  final http.Client _http;
  OpenAIImageClient({
    required this.endpoint,
    required this.apiKey,
    required this.model,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();
  @override
  Future<Uint8List> generateImage(String prompt) async {
    final timer = Stopwatch()..start();
    int? statusCode;
    Object? failure;
    StackTrace? trace;
    try {
      return await _generateImage(prompt, (status) => statusCode = status);
    } catch (error, stack) {
      failure = error;
      trace = stack;
      rethrow;
    } finally {
      AppLog.record(
        AppLogEvent.imageModelRequest,
        level: failure == null ? AppLogLevel.info : AppLogLevel.error,
        error: failure,
        stack: trace,
        durationMs: timer.elapsedMilliseconds,
        statusCode: statusCode,
      );
    }
  }

  Future<Uint8List> _generateImage(
    String prompt,
    void Function(int) onStatus,
  ) async {
    final response = await _http
        .post(
          Uri.parse(
            '${endpoint.replaceAll(RegExp(r'/+$'), '')}/images/generations',
          ),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode({
            'model': model,
            'prompt': prompt,
            'n': 1,
            'size': '1024x1024',
          }),
        )
        .timeout(const Duration(seconds: 180));
    onStatus(response.statusCode);
    if (response.statusCode != 200) {
      throw Exception('图片生成接口返回 ${response.statusCode}');
    }
    final data = (jsonDecode(
      utf8.decode(response.bodyBytes),
    ) as Map<String, dynamic>)['data'];
    if (data is! List || data.isEmpty || data.first is! Map) {
      throw const FormatException('图片接口未返回图片');
    }
    final item = data.first as Map;
    if (item['b64_json'] is String) {
      final encoded = item['b64_json'] as String;
      if (encoded.length > 28 * 1024 * 1024) {
        throw const FormatException('生成图片过大');
      }
      return base64Decode(encoded);
    }
    final uri = Uri.tryParse(item['url']?.toString() ?? '');
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      throw const FormatException('图片地址无效');
    }
    final image = await _http.get(uri).timeout(const Duration(seconds: 60));
    onStatus(image.statusCode);
    if (image.statusCode != 200 || image.bodyBytes.length > 20 * 1024 * 1024) {
      throw const FormatException('生成图片下载失败或过大');
    }
    return image.bodyBytes;
  }
}
