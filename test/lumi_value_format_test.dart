import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/features/editor/domain/lumi_value_format.dart';
import 'package:luminthor/src/rust/interpreter/environment.dart';

void main() {
  test('Vectors show texts in quotes and nested values', () {
    const value = Value.array([
      Value.int(1),
      Value.string('a'),
      Value.array([Value.bool(true), Value.null_()]),
    ]);
    expect(formatLumiValue(value), '[1, "a", [true, null]]');
    expect(lumiTypeName(value), 'vetor');
    expect(formatLumiValue(const Value.array([])), '[]');
    expect(lumiTypeName(const Value.array([])), 'vetor');
  });

  test('Matrices show one row per line', () {
    const matrix = Value.array([
      Value.array([Value.int(1), Value.int(2)]),
      Value.array([Value.int(3), Value.int(4)]),
    ]);
    expect(formatLumiValue(matrix), '[[1, 2],\n [3, 4]]');
    expect(lumiTypeName(matrix), 'matriz');
  });

  test('Scalars keep the debugger representation', () {
    expect(formatLumiValue(const Value.int(7)), '7');
    expect(formatLumiValue(const Value.float(2.5)), '2.5');
    expect(formatLumiValue(const Value.string('oi')), '"oi"');
    expect(lumiTypeName(const Value.string('oi')), 'texto');
    expect(
      formatLumiValue(
          const Value.function(name: 'f', params: ['a', 'b'], bodyIndex: 0)),
      'f(a, b)',
    );
  });
}
