import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

const _ink = ui.Color(0xFF17243B);
const _colors = [
  ui.Color(0xFF4265B0),
  ui.Color(0xFF368D76),
  ui.Color(0xFFAE7538),
  ui.Color(0xFF975B8E),
];
double _number(dynamic value) {
  if (value is! num || !value.isFinite || value.abs() > 1e12) {
    throw const FormatException('图中数值无效');
  }
  return value.toDouble();
}

String _label(dynamic value, [int limit = 60]) {
  if (value == null) return '';
  if (value is! String || value.length > limit) {
    throw const FormatException('图中文字过长或无效');
  }
  return value;
}

List<dynamic> _list(dynamic value, int maximum) {
  if (value is! List || value.isEmpty || value.length > maximum) {
    throw const FormatException('图形数据数量无效');
  }
  return value;
}

Map<String, dynamic> _map(dynamic value) {
  if (value is! Map<String, dynamic>) throw const FormatException('图形数据结构无效');
  return value;
}

Future<Uint8List> renderFigure(Map<String, dynamic> spec) async {
  final kind = spec['kind'];
  if (![
    'graph',
    'tree',
    'flow',
    'bar',
    'line',
    'scatter',
    'curve',
  ].contains(kind)) {
    throw const FormatException('需要图片模型绘制');
  }
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
  _text(
    canvas,
    _label(spec['title']),
    const ui.Offset(500, 18),
    width: 900,
    size: 26,
  );
  try {
    if (['graph', 'tree', 'flow'].contains(kind)) {
      _graph(canvas, spec);
    } else {
      _chart(canvas, spec);
    }
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(1000, 700);
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw const FormatException('图形无法导出');
        return data.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  } catch (_) {
    if (recorder.isRecording) recorder.endRecording().dispose();
    rethrow;
  }
}

void _text(
  ui.Canvas c,
  String value,
  ui.Offset center, {
  double width = 180,
  double size = 20,
  ui.Color color = _ink,
}) {
  final builder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: ui.TextAlign.center,
            fontSize: size,
            maxLines: 3,
          ),
        )
        ..pushStyle(
          ui.TextStyle(
            color: color,
            fontSize: size,
            fontFamily: 'Noto Sans SC',
            fontFamilyFallback: ['Microsoft YaHei', 'Arial'],
          ),
        )
        ..addText(value);
  final paragraph = builder.build()
    ..layout(ui.ParagraphConstraints(width: width));
  if (paragraph.didExceedMaxLines) {
    paragraph.dispose();
    throw const FormatException('图中文字无法完整显示，请简化标注或使用图片模型');
  }
  c.drawParagraph(paragraph, ui.Offset(center.dx - width / 2, center.dy));
  paragraph.dispose();
}

void _graph(ui.Canvas c, Map<String, dynamic> spec) {
  final nodes = _list(spec['nodes'], 30).map(_map).toList();
  final rawEdges = spec['edges'];
  if (rawEdges is! List || rawEdges.length > 80) {
    throw const FormatException('关系边无效');
  }
  final edges = rawEdges.map(_map).toList();
  final positions = <String, ui.Offset>{};
  for (final node in nodes) {
    final id = _label(node['id']);
    final x = _number(node['x']), y = _number(node['y']);
    if (id.isEmpty ||
        positions.containsKey(id) ||
        x < 0 ||
        x > 1 ||
        y < 0 ||
        y > 1) {
      throw const FormatException('节点编号或坐标无效');
    }
    _label(node['label'], 24);
    positions[id] = ui.Offset(90 + x * 820, 105 + y * 460);
  }
  for (final edge in edges) {
    final a = positions[edge['from']], b = positions[edge['to']];
    if (a == null || b == null || (b - a).distance < 85) {
      throw const FormatException('边端点无效或节点重叠');
    }
    final direction = (b - a) / (b - a).distance;
    final radius = spec['kind'] == 'flow'
        ? math.min(
            direction.dx.abs() < .0001
                ? double.infinity
                : 55 / direction.dx.abs(),
            direction.dy.abs() < .0001
                ? double.infinity
                : 35 / direction.dy.abs(),
          )
        : 40.0;
    final start = a + direction * radius, end = b - direction * radius;
    c.drawLine(
      start,
      end,
      ui.Paint()
        ..color = _ink
        ..strokeWidth = 2.5,
    );
    if (edge['directed'] == true || spec['kind'] == 'flow') {
      final normal = ui.Offset(-direction.dy, direction.dx);
      c.drawPath(
        ui.Path()
          ..moveTo(end.dx, end.dy)
          ..lineTo(
            (end - direction * 14 + normal * 7).dx,
            (end - direction * 14 + normal * 7).dy,
          )
          ..lineTo(
            (end - direction * 14 - normal * 7).dx,
            (end - direction * 14 - normal * 7).dy,
          )
          ..close(),
        ui.Paint()..color = _ink,
      );
    }
    final label = _label(edge['label'], 30);
    if (label.isNotEmpty) {
      final mid = (start + end) / 2;
      final normal = ui.Offset(-direction.dy, direction.dx);
      final clearance = normal.dx.abs() * 65 + normal.dy.abs() * 15 + 10;
      var labelCenter = mid + normal * clearance;
      bool fits(ui.Offset center) =>
          center.dx >= 70 &&
          center.dx <= 930 &&
          center.dy >= 70 &&
          center.dy <= 640;
      if (!fits(labelCenter)) labelCenter = mid - normal * clearance;
      if (!fits(labelCenter)) throw const FormatException('边标签无法在画布内完整显示');
      c.drawRect(
        ui.Rect.fromCenter(center: labelCenter, width: 130, height: 29),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );
      _text(
        c,
        label,
        labelCenter - const ui.Offset(0, 14),
        width: 130,
        size: 18,
      );
    }
  }
  for (final node in nodes) {
    final center = positions[node['id']]!;
    final shape = spec['kind'] == 'flow'
        ? (ui.Path()..addRRect(
            ui.RRect.fromRectAndRadius(
              ui.Rect.fromCenter(center: center, width: 110, height: 70),
              const ui.Radius.circular(8),
            ),
          ))
        : (ui.Path()..addOval(ui.Rect.fromCircle(center: center, radius: 40)));
    c.drawPath(shape, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    c.drawPath(
      shape,
      ui.Paint()
        ..color = _ink
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    _text(
      c,
      _label(node['label'], 24),
      center - const ui.Offset(0, 16),
      width: spec['kind'] == 'flow' ? 100 : 76,
      size: 18,
    );
  }
}

void _chart(ui.Canvas c, Map<String, dynamic> spec) {
  final bar = spec['kind'] == 'bar';
  final series = <List<ui.Offset>>[];
  final names = <String>[];
  List<String> categories = [];
  if (bar) {
    categories = _list(
      spec['categories'],
      20,
    ).map((e) => _label(e, 20)).toList();
    final values = _list(spec['values'], 20);
    if (values.length != categories.length) {
      throw const FormatException('分类和数值数量不一致');
    }
    series.add([
      for (var i = 0; i < values.length; i++)
        ui.Offset(i.toDouble(), _number(values[i])),
    ]);
    names.add('');
  } else {
    for (final raw in _list(spec['series'], 4)) {
      final s = _map(raw);
      names.add(_label(s['name'], 30));
      series.add(
        _list(s['points'], 400).map((p) {
          final point = _map(p);
          return ui.Offset(_number(point['x']), _number(point['y']));
        }).toList(),
      );
    }
  }
  final points = series.expand((s) => s).toList();
  var minX = points.map((p) => p.dx).reduce(math.min),
      maxX = points.map((p) => p.dx).reduce(math.max);
  var minY = points.map((p) => p.dy).reduce(math.min),
      maxY = points.map((p) => p.dy).reduce(math.max);
  if (bar) {
    minX = -.5;
    maxX = categories.length - .5;
    minY = math.min(0, minY);
    maxY = math.max(0, maxY);
  }
  if (minX == maxX) {
    minX -= 1;
    maxX += 1;
  }
  if (minY == maxY) {
    minY -= 1;
    maxY += 1;
  }
  ui.Offset position(ui.Offset p) => ui.Offset(
    120 + (p.dx - minX) / (maxX - minX) * 780,
    560 - (p.dy - minY) / (maxY - minY) * 420,
  );
  final pen = ui.Paint()
    ..color = _ink
    ..strokeWidth = 2;
  c.drawLine(const ui.Offset(120, 140), const ui.Offset(120, 560), pen);
  c.drawLine(const ui.Offset(120, 560), const ui.Offset(900, 560), pen);
  for (var i = 0; i <= 4; i++) {
    final y = 560 - i * 105.0;
    c.drawLine(
      ui.Offset(120, y),
      ui.Offset(900, y),
      ui.Paint()..color = const ui.Color(0xFFE2E6EE),
    );
    _text(
      c,
      (minY + (maxY - minY) * i / 4).toStringAsPrecision(3),
      ui.Offset(68, y - 12),
      width: 90,
      size: 17,
    );
    if (!bar) {
      final x = 120 + i * 195.0;
      _text(
        c,
        (minX + (maxX - minX) * i / 4).toStringAsPrecision(3),
        ui.Offset(x, 568),
        width: 130,
        size: 17,
      );
    }
  }
  for (var s = 0; s < series.length; s++) {
    final color = _colors[s % _colors.length];
    if (bar) {
      for (var i = 0; i < series[s].length; i++) {
        final top = position(series[s][i]),
            base = position(ui.Offset(i.toDouble(), 0));
        c.drawRect(
          ui.Rect.fromLTRB(
            top.dx - 260 / categories.length,
            math.min(top.dy, base.dy),
            top.dx + 260 / categories.length,
            math.max(top.dy, base.dy),
          ),
          ui.Paint()..color = color,
        );
        _text(
          c,
          categories[i],
          ui.Offset(top.dx, 570),
          width: 780 / categories.length,
          size: 17,
        );
        _text(
          c,
          series[s][i].dy.toStringAsPrecision(3),
          ui.Offset(top.dx, top.dy + (series[s][i].dy >= 0 ? -25 : 4)),
          width: 120,
          size: 16,
        );
      }
    } else {
      final path = ui.Path();
      for (var i = 0; i < series[s].length; i++) {
        final p = position(series[s][i]);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
        if (spec['kind'] != 'curve') {
          c.drawCircle(p, 5, ui.Paint()..color = color);
        }
      }
      if (spec['kind'] != 'scatter') {
        c.drawPath(
          path,
          ui.Paint()
            ..color = color
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      _text(
        c,
        names[s],
        ui.Offset(200 + s * 190.0, 80),
        width: 185,
        size: 18,
        color: color,
      );
    }
  }
  _text(c, _label(spec['xLabel']), const ui.Offset(510, 630), width: 800);
  _text(
    c,
    _label(spec['yLabel']),
    const ui.Offset(110, 85),
    width: 200,
    size: 18,
  );
}
