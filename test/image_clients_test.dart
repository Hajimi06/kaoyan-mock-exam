import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mock_exam/src/services/llm_client.dart';
import 'package:mock_exam/src/services/image_generation_client.dart';

void main() {
  test('vision review sends actual PNG as data URL', () async {
    final client = OpenAICompatibleClient(
      endpoint: 'https://e/v1',
      apiKey: 'key',
      model: 'vision',
      supportsVision: true,
      httpClient: MockClient((request) async {
        final body = jsonDecode(request.body) as Map;
        final content = body['messages'][1]['content'] as List;
        expect(content[1]['image_url']['url'], 'data:image/png;base64,AQID');
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': '{"pass":true}'},
              },
            ],
          }),
          200,
        );
      }),
    );
    expect(
      await client.generateJsonWithImage(
        systemPrompt: '审核',
        userPrompt: '题目',
        image: Uint8List.fromList([1, 2, 3]),
      ),
      '{"pass":true}',
    );
  });
  test('image generation accepts base64 and does not send unsupported response_format', () async {
    final client = OpenAIImageClient(
      endpoint: 'https://e/v1/',
      apiKey: 'key',
      model: 'image',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/v1/images/generations');
        expect(
          (jsonDecode(request.body) as Map).containsKey('response_format'),
          false,
        );
        return http.Response('{"data":[{"b64_json":"AQID"}]}', 200);
      }),
    );
    expect(await client.generateImage('图'), [1, 2, 3]);
  });
  test('downloaded image does not receive API authorization', () async {
    final client = OpenAIImageClient(
      endpoint: 'https://e/v1',
      apiKey: 'key',
      model: 'image',
      httpClient: MockClient((request) async {
        if (request.method == 'POST') {
          return http.Response(
            '{"data":[{"url":"https://cdn.example/img.png"}]}',
            200,
          );
        }
        expect(request.headers.containsKey('Authorization'), false);
        return http.Response.bytes([1, 2, 3], 200);
      }),
    );
    expect(await client.generateImage('图'), [1, 2, 3]);
  });
}
