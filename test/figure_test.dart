import 'dart:math';
import 'dart:io';

import 'package:flutter/services.dart';

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/figure_plan.dart';
import 'package:mock_exam/src/services/figure_service.dart';
import 'package:mock_exam/src/services/image_generation_client.dart';

class FakeImageClient implements ImageGenerationClient {
  int calls = 0;
  final Uint8List bytes;
  FakeImageClient(this.bytes);
  @override
  Future<Uint8List> generateImage(String prompt) async {
    calls++;
    return bytes;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Noto Sans SC',
    )..addFont(rootBundle.load('assets/fonts/NotoSansSC.ttf'))).load();
  });
  test(
    'figure count varies by paper within configured proportional bounds',
    () {
      final options = FigureOptions(
        enabled: true,
        minPercent: 10,
        maxPercent: 25,
      );
      final random = Random(123);
      final counts = <int>{};
      for (var i = 0; i < 40; i++) {
        final slots = options.plan(40, random);
        expect(slots.length, inInclusiveRange(4, 10));
        expect(slots.every((s) => s >= 0 && s < 40), true);
        counts.add(slots.length);
      }
      expect(counts.length, greaterThan(1));
      expect(options.plan(100, random).length, inInclusiveRange(10, 25));
      expect(const FigureOptions().plan(40, random), isEmpty);
      expect(
        () => FigureOptions(
          enabled: true,
          minPercent: 40,
          maxPercent: 10,
        ).plan(40, random),
        throwsArgumentError,
      );
    },
  );
  test(
    'all program figure families render PNG and bypass image model',
    () async {
      final specs = <Map<String, dynamic>>[
        for (final kind in ['graph', 'tree', 'flow'])
          {
            'kind': kind,
            'title': '图',
            'prompt': '两节点关系',
            'nodes': [
              {'id': 'a', 'label': 'A', 'x': .3, 'y': .3},
              {'id': 'b', 'label': 'B', 'x': .7, 'y': .7},
            ],
            'edges': [
              {'from': 'a', 'to': 'b', 'label': '关系', 'directed': true},
            ],
          },
        {
          'kind': 'bar',
          'categories': ['甲', '乙'],
          'values': [2, -1],
          'prompt': '柱状图',
        },
        for (final kind in ['line', 'scatter', 'curve'])
          {
            'kind': kind,
            'prompt': '数据图',
            'series': [
              {
                'name': '曲线',
                'points': [
                  {'x': 0, 'y': 1},
                  {'x': 1, 'y': 2},
                  {'x': 2, 'y': 0},
                ],
              },
            ],
          },
      ];
      final fallback = FakeImageClient(Uint8List(0));
      for (final spec in specs) {
        final bytes = await FigureService(fallback: fallback).create(spec);
        if (spec['kind'] == 'flow') {
          await File('.dart_tool/figure-preview.png').writeAsBytes(bytes);
        }
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 1000);
        frame.image.dispose();
        codec.dispose();
      }
      expect(fallback.calls, 0);
    },
  );
  test(
    'unsupported figure uses model fallback and invalid images are rejected',
    () async {
      final png = await FigureService().create({
        'kind': 'bar',
        'categories': ['甲'],
        'values': [1],
        'prompt': '图',
      });
      final fallback = FakeImageClient(png);
      expect(
        await FigureService(fallback: fallback)
            .create({'kind': 'model', 'prompt': '植物示意图'}),
        isNotEmpty,
      );
      expect(fallback.calls, 1);
      await expectLater(
        FigureService().create({'kind': 'model', 'prompt': '图'}),
        throwsException,
      );
      await expectLater(
        FigureService(fallback: FakeImageClient(Uint8List.fromList([1, 2, 3])))
            .create({'kind': 'model', 'prompt': '图'}),
        throwsException,
      );
    },
  );

  test('short labeled directed edge keeps its arrow visible', () async {
    final bytes = await FigureService().create({
      'kind': 'graph',
      'prompt': '有向图',
      'nodes': [
        {'id': 'a', 'label': 'A', 'x': .3, 'y': .5},
        {'id': 'b', 'label': 'B', 'x': .5, 'y': .5},
      ],
      'edges': [
        {'from': 'a', 'to': 'b', 'label': '5', 'directed': true},
      ],
    });
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final pixels = await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    expect(pixels!.getUint8((335 * 1000 + 452) * 4), lessThan(200));
    frame.image.dispose();
    codec.dispose();
  });
}
