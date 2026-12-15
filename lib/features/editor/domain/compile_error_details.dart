import 'package:luminthor/src/rust/ast.dart';
import 'package:luminthor/src/rust/errors.dart';

/// What the console shows about an error, whatever stage reported it.
extension CompileErrorDetails on CompileError {
  String get stage => switch (this) {
        CompileError_LexerError() => 'Erro Léxico',
        CompileError_ParserError() => 'Erro de Sintaxe',
        CompileError_SemanticError() => 'Erro Semântico',
        CompileError_RuntimeError() => 'Erro de Execução',
      };

  Span? get location => switch (this) {
        CompileError_LexerError(:final span) => span,
        CompileError_ParserError(:final span) => span,
        CompileError_SemanticError(:final span) => span,
        CompileError_RuntimeError(:final span) => span,
      };

  /// What the parser could accept at [location].
  List<String> get expectedTokens => switch (this) {
        CompileError_ParserError(:final expected) => expected,
        _ => const [],
      };

  String? get hint => switch (this) {
        CompileError_SemanticError(:final suggestion) => suggestion,
        _ => null,
      };

  List<String> get frames => switch (this) {
        CompileError_RuntimeError(:final callStack) => callStack,
        _ => const [],
      };
}
