import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/src/services/weight_calculator.dart';

void main() {
  test('按出现次数归一化为权重', () {
    final counts = {1: 5, 2: 3, 3: 2};
    final weights = computeWeights(counts);
    expect(weights[1], closeTo(0.5, 1e-9));
    expect(weights[2], closeTo(0.3, 1e-9));
    expect(weights[3], closeTo(0.2, 1e-9));
  });

  test('空输入返回空', () {
    expect(computeWeights({}), isEmpty);
  });

  test('全零计数返回均等权重', () {
    final weights = computeWeights({1: 0, 2: 0});
    expect(weights[1], closeTo(0.5, 1e-9));
    expect(weights[2], closeTo(0.5, 1e-9));
  });
}
