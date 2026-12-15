import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/analysis_header.dart';
import 'package:luminthor/src/rust/ast.dart';

/// Abstract syntax tree of the last compilation, as nested cards.
class AstTab extends ConsumerWidget {
  const AstTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(editorProvider.select((s) => s.compileResult));
    final ast = result?.ast;
    if (ast == null) {
      return AnalysisPlaceholder(
        icon: AppIcons.listTree,
        text: result == null
            ? 'Execute o código para ver a árvore de sintaxe.'
            : 'O código tem erros, então a árvore não foi montada. Corrija e execute de novo.',
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const AnalysisHeader(
          title: 'Árvore de sintaxe', stage: 'Análise sintática'),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              8, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
          child: _AstNode(key: ObjectKey(ast), node: ast),
        ),
      ),
    ]);
  }
}

class _AstNode extends StatefulWidget {
  final AstNodeView node;

  const _AstNode({super.key, required this.node});

  @override
  State<_AstNode> createState() => _AstNodeState();
}

class _AstNodeState extends State<_AstNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  late final Animation<double> _expandAnimation =
      CurvedAnimation(parent: _expandController, curve: Curves.easeOutCubic);
  bool _expanded = true;

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    _expanded ? _expandController.forward() : _expandController.reverse();
  }

  Color _typeColor(AppTokens t) => switch (widget.node.nodeType.toLowerCase()) {
        'program' => t.voltText,
        'statement' ||
        'vardecl' ||
        'assignment' ||
        'print' ||
        'if' ||
        'while' ||
        'for' ||
        'fndecl' ||
        'return' =>
          t.synType,
        'expression' || 'binaryop' || 'unaryop' || 'call' => t.synFunction,
        'literal' ||
        'int' ||
        'float' ||
        'string' ||
        'bool' ||
        'null' =>
          t.synNumber,
        _ => t.ink,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final node = widget.node;
    final hasChildren = node.children.isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        SizedBox(
          width: 28,
          child: hasChildren
              ? Semantics(
                  button: true,
                  label: _expanded ? 'Recolher' : 'Expandir',
                  child: InkResponse(
                    onTap: _toggle,
                    radius: 22,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: RotationTransition(
                        turns: Tween<double>(begin: -.25, end: 0)
                            .animate(_expandAnimation),
                        child: Icon(AppIcons.chevronDown,
                            size: 18, color: t.inkMuted),
                      ),
                    ),
                  ),
                )
              : null,
        ),
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            color: t.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: node.label, style: AppText.label),
                          if (node.value != null) ...[
                            TextSpan(
                                text: ' = ',
                                style:
                                    AppText.code.copyWith(color: t.inkMuted)),
                            TextSpan(
                                text: node.value,
                                style:
                                    AppText.code.copyWith(color: t.synString)),
                          ],
                        ])),
                        Text(node.nodeType,
                            style: AppText.codeSmall
                                .copyWith(color: _typeColor(t))),
                      ]),
                ),
                const SizedBox(width: 8),
                Text('${node.span.line}:${node.span.column}',
                    style: AppText.codeSmall.copyWith(color: t.inkMuted)),
              ]),
            ),
          ),
        ),
      ]),
      if (hasChildren)
        SizeTransition(
          sizeFactor: _expandAnimation,
          alignment: AlignmentDirectional.topStart,
          child: Container(
            margin: const EdgeInsets.only(left: 13),
            decoration:
                BoxDecoration(border: Border(left: BorderSide(color: t.line))),
            child: Column(children: [
              for (final child in node.children) _AstNode(node: child),
            ]),
          ),
        ),
    ]);
  }
}
