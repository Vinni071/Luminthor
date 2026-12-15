import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/analysis_header.dart';
import 'package:luminthor/src/rust/lexer.dart';

/// Every token found by the lexer, in source order.
class TokensTab extends ConsumerWidget {
  const TokensTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens =
        ref.watch(editorProvider.select((s) => s.compileResult?.tokens));
    if (tokens == null || tokens.isEmpty) {
      return AnalysisPlaceholder(
        icon: AppIcons.braces,
        text: tokens == null
            ? 'Execute o código para ver os tokens.'
            : 'Nenhum token encontrado neste código.',
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AnalysisHeader(
          title: tokens.length == 1 ? '1 token' : '${tokens.length} tokens',
          stage: 'Análise léxica'),
      Expanded(
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(
              16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
          itemCount: tokens.length,
          itemBuilder: (context, index) => _TokenRow(token: tokens[index]),
        ),
      ),
    ]);
  }
}

class _TokenRow extends StatelessWidget {
  final TokenInfo token;

  const _TokenRow({required this.token});

  (String, Color) _category(AppTokens t) {
    final type = token.tokenType;
    if (type.startsWith('Keyword')) return ('Palavra-chave', t.synKeyword);
    if (type.startsWith('Operator')) return ('Operador', t.ink);
    if (type.startsWith('Delimiter')) return ('Delimitador', t.inkMuted);
    if (type.startsWith('Identifier')) return ('Identificador', t.synFunction);
    if (type.startsWith('Comment')) return ('Comentário', t.synComment);
    if (type.startsWith('Literal(string)')) return ('Literal', t.synString);
    if (type.startsWith('Literal(integer)') ||
        type.startsWith('Literal(float)')) {
      return ('Literal', t.synNumber);
    }
    if (type.startsWith('Literal')) return ('Literal', t.synType);
    return (type.split('(').first, t.danger);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (category, color) = _category(t);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: t.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(token.lexeme.replaceAll('\n', r'\n'),
              style: AppText.code
                  .copyWith(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: category,
                    style: AppText.caption.copyWith(color: t.ink)),
                TextSpan(
                    text: '  ${token.tokenType}',
                    style: AppText.caption.copyWith(color: t.inkMuted)),
              ])),
              Text('${token.line}:${token.column}',
                  style: AppText.codeSmall.copyWith(color: t.inkMuted)),
            ],
          ),
        ]),
      ),
    );
  }
}
