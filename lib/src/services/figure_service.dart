import 'dart:typed_data';
import 'dart:ui' as ui;

import 'figure_renderer.dart';
import 'image_generation_client.dart';

class FigureService {
  final ImageGenerationClient? fallback;
  FigureService({this.fallback});
  Future<Uint8List> create(
    Map<String, dynamic> spec, {
    Future<void> Function()? beforeModelRequest,
  }) async {
    try {
      return await renderFigure(spec);
    } on FormatException {
      final prompt = spec['prompt'];
      if (fallback == null || prompt is! String || prompt.trim().isEmpty) {
        throw const FormatException('程序无法绘制此图，且未配置图片生成接口或缺少绘图描述');
      }
      await beforeModelRequest?.call();
      final bytes = await fallback!.generateImage(
        '请绘制用于考试题目的配图，清晰、准确、无水印，不标注答案。\n$prompt',
      );
      if (bytes.isEmpty || bytes.length > 20 * 1024 * 1024) {
        throw const FormatException('图片数据无效');
      }
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        try {
          final png = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (png == null) throw const FormatException('无法读取生成图片');
          return png.buffer.asUint8List();
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    }
  }
}
