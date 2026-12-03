import '../models/models.dart';

String questionTypeSchema(String type) {
  final answer = switch (type) {
    kQuestionTypeSingle => '"options":["A","B","C","D"],"answer":0',
    kQuestionTypeMultiple => '"options":["A","B","C","D"],"answer":[0,2]',
    _ => '"answers":["参考答案或各空答案"]',
  };
  return '本次只生成 1 道$type题。若前文模板与此要求冲突，以本段为准。'
      '严格输出 JSON：{"type":"$type","stem":"题干",$answer,'
      '"explanation":"完整解析","difficulty":"medium"}。'
      '${type == kQuestionTypeSingle
          ? 'answer 为唯一正确选项下标（0–3）。'
          : type == kQuestionTypeMultiple
          ? 'answer 为全部正确选项下标数组（0–3），至少两个且不重复。'
          : 'answers 为非空字符串数组，按题干各空或小题顺序给出完整参考答案；不输出选择题选项。'}';
}

List<String> planQuestionTypes(Map<String, int>? counts, int total) {
  final values = counts ?? {kQuestionTypeSingle: total};
  if (total < 1 ||
      values.keys.any((k) => !kQuestionTypes.contains(k)) ||
      values.values.any((v) => v < 0) ||
      values.values.fold<int>(0, (a, b) => a + b) != total) {
    throw ArgumentError('题型题数之和必须等于计划题数 $total');
  }
  final slots = <(double, String)>[];
  for (final type in kQuestionTypes) {
    final count = values[type] ?? 0;
    for (var i = 0; i < count; i++) {
      slots.add(((i + .5) / count, type));
    }
  }
  slots.sort((a, b) {
    final order = a.$1.compareTo(b.$1);
    return order != 0
        ? order
        : kQuestionTypes.indexOf(a.$2).compareTo(kQuestionTypes.indexOf(b.$2));
  });
  return slots.map((s) => s.$2).toList();
}
