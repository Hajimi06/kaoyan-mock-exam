import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mock_exam/src/services/llm_client.dart';

void main() {
  test('解析 OpenAI 兼容响应', () async {
    final mock = MockClient((req) async {
      expect(req.headers['Authorization'], 'Bearer k');
      return http.Response(
        jsonEncode({'choices': [{'message': {'content': '{"a":1}'}}]}), 200,
        headers: {'content-type': 'application/json; charset=utf-8'});
    });
    final c = OpenAICompatibleClient(endpoint: 'https://e/v1', apiKey: 'k', model: 'm', httpClient: mock);
    expect(await c.generateJson(systemPrompt: 's', userPrompt: 'u'), '{"a":1}');
  });

  test('非 200 抛异常', () async {
    final mock = MockClient((req) async => http.Response('err', 401));
    final c = OpenAICompatibleClient(endpoint: 'https://e/v1', apiKey: 'k', model: 'm', httpClient: mock);
    expect(() => c.generateJson(systemPrompt: 's', userPrompt: 'u'), throwsA(isA<LLMException>()));
  });
}
