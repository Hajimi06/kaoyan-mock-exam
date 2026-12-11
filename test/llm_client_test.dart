import 'dart:convert';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mock_exam/src/data/database.dart';
import 'package:mock_exam/src/services/app_log.dart';
import 'package:mock_exam/src/services/llm_client.dart';

void main() {
  test('组卷模型日志保存实际 token 和阶段，缺少用量时留空', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final store = AppLogStore(db);
    final previousStore = AppLog.store;
    AppLog.store = store;
    addTearDown(() => AppLog.store = previousStore);

    var requests = 0;
    final client = OpenAICompatibleClient(
      endpoint: 'https://e/v1',
      apiKey: 'not-for-logs',
      model: 'm',
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': '{"ok":true}'},
              },
            ],
            if (++requests == 1)
              'usage': {
                'prompt_tokens': 14,
                'completion_tokens': 6,
                'total_tokens': 20,
              },
          }),
          200,
        ),
      ),
    );

    await trackModelStage(
      ModelRequestStage.review,
      () =>
          client.generateJson(systemPrompt: 'private prompt', userPrompt: 'u'),
    );
    await client.generateJson(systemPrompt: 's', userPrompt: 'u');
    final rows = await store.read(category: AppLogCategory.model);
    final first = rows.last;
    expect(first.details, containsPair('modelStage', 'review'));
    expect(first.details, containsPair('inputTokens', 14));
    expect(first.details, containsPair('outputTokens', 6));
    expect(first.details, containsPair('totalTokens', 20));
    expect(rows.first.details.keys, isNot(contains('totalTokens')));
    expect(rows.first.details.keys, isNot(contains('modelStage')));
    expect(first.toJson().toString(), isNot(contains('private prompt')));
  });

  test('解析 OpenAI 兼容响应', () async {
    final mock = MockClient((req) async {
      expect(req.headers['Authorization'], 'Bearer k');
      return http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {'content': '{"a":1}'},
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final c = OpenAICompatibleClient(
      endpoint: 'https://e/v1',
      apiKey: 'k',
      model: 'm',
      httpClient: mock,
    );
    expect(await c.generateJson(systemPrompt: 's', userPrompt: 'u'), '{"a":1}');
  });

  test('非 200 抛异常', () async {
    final mock = MockClient((req) async => http.Response('err', 401));
    final c = OpenAICompatibleClient(
      endpoint: 'https://e/v1',
      apiKey: 'k',
      model: 'm',
      httpClient: mock,
    );
    expect(
      () => c.generateJson(systemPrompt: 's', userPrompt: 'u'),
      throwsA(isA<LLMException>()),
    );
  });

  test('request timeout can be configured for syllabus imports', () async {
    final pending = Completer<http.Response>();
    final client = OpenAICompatibleClient(
      endpoint: 'https://e/v1',
      apiKey: 'k',
      model: 'm',
      requestTimeout: const Duration(milliseconds: 1),
      httpClient: MockClient((request) => pending.future),
    );
    await expectLater(
      client.generateJson(systemPrompt: 's', userPrompt: 'u'),
      throwsA(isA<TimeoutException>()),
    );
    pending.complete(http.Response('{"choices":[]}', 200));
  });
}
