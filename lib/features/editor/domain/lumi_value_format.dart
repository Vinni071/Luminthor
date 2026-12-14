import 'package:luminthor/src/rust/interpreter/environment.dart';

/// Lumi's name for the type of [value], as used in the engine's messages.
String lumiTypeName(Value value) => switch (value) {
      Value_Int() => 'inteiro',
      Value_Float() => 'decimal',
      Value_String() => 'texto',
      Value_Bool() => 'booleano',
      Value_Null() => 'nulo',
      Value_Array(:final field0) => isLumiMatrix(field0) ? 'matriz' : 'vetor',
      Value_Function() => 'função',
    };

/// A vector whose elements are all vectors, shown one row per line.
bool isLumiMatrix(List<Value> items) =>
    items.isNotEmpty && items.every((item) => item is Value_Array);

/// How the debugger shows [value]: texts in quotes, vectors as `[1, 2]` and
/// matrices with one row per line.
String formatLumiValue(Value value) => switch (value) {
      Value_Array(:final field0) when isLumiMatrix(field0) =>
        '[${field0.map(formatLumiValue).join(',\n ')}]',
      Value_Array(:final field0) =>
        '[${field0.map(formatLumiValue).join(', ')}]',
      Value_Int(:final field0) => '$field0',
      Value_Float(:final field0) => '$field0',
      Value_String(:final field0) => '"$field0"',
      Value_Bool(:final field0) => '$field0',
      Value_Null() => 'null',
      Value_Function(:final name, :final params) =>
        '$name(${params.join(', ')})',
    };
