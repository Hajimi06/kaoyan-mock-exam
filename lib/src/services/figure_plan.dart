import 'dart:math';

class FigureOptions {
  final bool enabled;
  final int minPercent, maxPercent;
  const FigureOptions({
    this.enabled = false,
    this.minPercent = 10,
    this.maxPercent = 25,
  });
  (int, int) bounds(int total) {
    if (total < 1 ||
        minPercent < 0 ||
        maxPercent > 100 ||
        minPercent > maxPercent) {
      throw ArgumentError('带图比例范围应为 0–100%，且下限不能超过上限');
    }
    final lo = (total * minPercent / 100).ceil();
    final hi = (total * maxPercent / 100).floor();
    return lo <= hi
        ? (lo, hi)
        : ((total * minPercent / 100).floor(), lo.clamp(0, total));
  }

  Set<int> plan(int total, Random random) {
    if (!enabled) return {};
    final (lo, hi) = bounds(total);
    final count = lo + random.nextInt(hi - lo + 1);
    return (List<int>.generate(
      total,
      (i) => i,
    )..shuffle(random)).take(count).toSet();
  }
}

const figurePrompt = '''
本题必须包含一张作答所必需的配图，题干应明确引用图。JSON增加figure字段。
优先用程序绘图，kind可为graph(关系图)、flow(流程图)、tree(树图)、bar(柱状图)、line(折线图)、scatter(散点图)、curve(坐标曲线)。
graph/flow/tree格式：{"kind":"graph","title":"标题","prompt":"完整精确的备用绘图描述，不含答案","nodes":[{"id":"a","label":"A","x":0.2,"y":0.3},{"id":"b","label":"B","x":0.7,"y":0.6}],"edges":[{"from":"a","to":"b","label":"关系","directed":true}]}。
节点最多30个，坐标0到1，避免重叠。流程图节点为矩形，关系图和树图节点为圆形。边可带权值，不画自环。
bar格式：{"kind":"bar","title":"标题","prompt":"完整绘图描述","xLabel":"类别","yLabel":"数量","categories":["甲","乙"],"values":[2,4]}。
line/scatter/curve格式：{"kind":"curve","title":"标题","prompt":"完整绘图描述","xLabel":"横轴量及单位","yLabel":"纵轴量及单位","series":[{"name":"曲线名称","points":[{"x":0,"y":1},{"x":1,"y":2}]}]}。曲线须给足够密集的采样点，不输出函数代码。所有图均应完整提供用于判题的数据，图内不要标注正确答案。
仅当以上格式无法准确表达该科目所需图像时，使用{"kind":"model","prompt":"完整绘图要求，包含题目中需要的全部结构、数值、符号、标注，禁止泄露答案"}，交给图片模型生成。不要为追求复杂效果而放弃程序绘图。
''';
