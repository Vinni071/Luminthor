import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/compile_error_details.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/src/rust/errors.dart';

enum _ConsoleView { output, diagnostics }

/// Sheet under the code with the program's output and its errors.
class ConsolePanel extends ConsumerStatefulWidget {
  final double contentHeight;

  /// False when the keyboard leaves room only for the program's input.
  final bool showHeader;

  const ConsolePanel(
      {super.key, this.contentHeight = 200, this.showHeader = true});

  @override
  ConsumerState<ConsolePanel> createState() => _ConsolePanelState();
}

class _ConsolePanelState extends ConsumerState<ConsolePanel>
    with SingleTickerProviderStateMixin {
  _ConsoleView _view = _ConsoleView.output;
  late final AnimationController _expandController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: 1,
  );
  late final Animation<double> _expandAnimation =
      CurvedAnimation(parent: _expandController, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    ref.listenManual(editorProvider.select((s) => s.compileResult), (_, next) {
      if (next == null || !mounted) return;
      _show(next.errors.isNotEmpty
          ? _ConsoleView.diagnostics
          : _ConsoleView.output);
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  bool get _expanded =>
      _expandController.isCompleted ||
      _expandController.status == AnimationStatus.forward;

  void _setExpanded(bool expanded) {
    expanded ? _expandController.forward() : _expandController.reverse();
    setState(() {});
  }

  void _show(_ConsoleView view) {
    _view = view;
    _setExpanded(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final state = ref.watch(editorProvider);
    final errors = state.compileResult?.errors ?? const <CompileError>[];
    return Container(
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: widget.showHeader
            ? const BorderRadius.vertical(top: Radius.circular(AppRadius.lg))
            : null,
        border: widget.showHeader ? Border.all(color: t.line) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showHeader) _header(t, state, errors),
          SizeTransition(
            sizeFactor: _expandAnimation,
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              height: widget.contentHeight,
              width: double.infinity,
              child: switch (_view) {
                _ConsoleView.output => _output(state, errors.isNotEmpty),
                _ConsoleView.diagnostics => _diagnostics(errors, state.source),
              },
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }

  Widget _header(AppTokens t, CompilerState state, List<CompileError> errors) {
    final dense = MediaQuery.sizeOf(context).width < 360;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setExpanded(!_expanded),
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity != 0) _setExpanded(velocity < 0);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
        child: Column(children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
                color: t.lineStrong,
                borderRadius: BorderRadius.circular(AppRadius.pill)),
          ),
          const SizedBox(height: 4),
          Row(children: [
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _ConsoleTab(
                      icon: AppIcons.terminal,
                      label: 'Saída',
                      selected: _view == _ConsoleView.output,
                      dense: dense,
                      onTap: () => _show(_ConsoleView.output)),
                  _ConsoleTab(
                      icon: AppIcons.bug,
                      label: 'Diagnósticos',
                      selected: _view == _ConsoleView.diagnostics,
                      dense: dense,
                      onTap: () => _show(_ConsoleView.diagnostics)),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            if (errors.isNotEmpty)
              AppBadge(errors.length == 1 ? '1 erro' : '${errors.length} erros',
                  icon: AppIcons.triangleAlert, tone: BadgeTone.danger)
            else if (state.compileResult?.success ?? false)
              const AppBadge('Sucesso',
                  icon: AppIcons.check, tone: BadgeTone.success),
            IconButton(
              tooltip: _expanded ? 'Recolher console' : 'Expandir console',
              onPressed: () => _setExpanded(!_expanded),
              icon: AnimatedRotation(
                turns: _expanded ? 0 : .5,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                child: Icon(AppIcons.chevronDown, size: 18, color: t.inkMuted),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _output(CompilerState state, bool hasErrors) {
    if (state.isAwaitingInput) {
      return Column(children: [
        Expanded(
            child:
                _ConsoleOutput(output: state.visibleOutput, followEnd: true)),
        _ConsoleInputField(
            onSubmit: ref.read(editorProvider.notifier).submitInput),
      ]);
    }
    if (state.visibleOutput.isNotEmpty) {
      return _ConsoleOutput(output: state.visibleOutput);
    }
    return _ConsoleMessage(
      icon: hasErrors ? AppIcons.circleAlert : AppIcons.terminal,
      text: hasErrors
          ? 'O código tem erros e não chegou a imprimir nada.'
          : state.isDebugging
              ? 'Nada foi impresso até este passo.'
              : state.compileResult != null
                  ? 'O programa terminou sem imprimir nada.'
                  : 'A saída do programa aparece aqui.\nToque em Executar para rodar o código.',
    );
  }

  Widget _diagnostics(List<CompileError> errors, String source) {
    if (errors.isEmpty) {
      return const _ConsoleMessage(
          icon: AppIcons.circleCheck,
          text: 'Tudo limpo! Nenhum erro encontrado.');
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      itemCount: errors.length,
      itemBuilder: (context, index) =>
          _ErrorCard(error: errors[index], source: source),
    );
  }
}

class _ConsoleTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  /// Drops the icon, to fit narrow phones.
  final bool dense;
  final VoidCallback onTap;

  const _ConsoleTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.dense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = selected ? t.ink : t.inkMuted;
    return Semantics(
      selected: selected,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          minimumSize: const Size(44, 44),
          padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10),
          textStyle: AppText.label.copyWith(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        ),
        icon: dense ? null : Icon(icon, size: 16),
        label: Text(label),
      ),
    );
  }
}

class _ConsoleMessage extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ConsoleMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 24, color: t.inkSubtle),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: AppText.caption
                  .copyWith(fontSize: 13, height: 19 / 13, color: t.inkMuted)),
        ]),
      ),
    );
  }
}

/// One error: where it is, the line of code and how to fix it.
class _ErrorCard extends StatelessWidget {
  final CompileError error;
  final String source;

  const _ErrorCard({required this.error, required this.source});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final span = error.location;
    final lines = source.split('\n');
    final codeLine = span != null && span.line > 0 && span.line <= lines.length
        ? lines[span.line - 1]
        : null;
    final hint = error.hint;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: t.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(AppIcons.triangleAlert, size: 20, color: t.danger),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(error.stage,
                    style: AppText.label
                        .copyWith(color: t.ink, fontWeight: FontWeight.w700)),
                if (span != null && span.line > 0)
                  Text('Linha ${span.line}, Coluna ${span.column}',
                      style: AppText.caption.copyWith(color: t.inkMuted)),
              ],
            ),
            const SizedBox(height: 2),
            Text(error.message,
                style: AppText.body
                    .copyWith(fontSize: 13, height: 19 / 13, color: t.ink)),
            if (codeLine != null && span != null) ...[
              const SizedBox(height: 8),
              _CodeExcerpt(line: codeLine, column: span.column),
            ],
            if (error.expectedTokens.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Esperado: ${error.expectedTokens.join(', ')}',
                  style: AppText.codeSmall.copyWith(color: t.ink)),
            ],
            if (hint != null) ...[
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(AppIcons.lightbulb, size: 16, color: t.voltText),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Dica: $hint',
                      style: AppText.label
                          .copyWith(fontSize: 13, color: t.voltText)),
                ),
              ]),
            ],
            if (error.frames.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Chamadas até o erro',
                  style: AppText.caption.copyWith(color: t.inkMuted)),
              for (final frame in error.frames)
                Row(children: [
                  Icon(AppIcons.cornerDownRight, size: 14, color: t.inkMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(frame,
                        style: AppText.codeSmall.copyWith(color: t.ink)),
                  ),
                ]),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// The line with the error and a caret under its column.
class _CodeExcerpt extends StatelessWidget {
  final String line;
  final int column;

  const _CodeExcerpt({required this.line, required this.column});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
          color: t.surface, borderRadius: BorderRadius.circular(AppRadius.sm)),
      // Scrolls instead of wrapping, so the caret stays under the error.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(line,
              softWrap: false, style: AppText.codeSmall.copyWith(color: t.ink)),
          ExcludeSemantics(
            child: Text('${' ' * (column > 0 ? column - 1 : 0)}^',
                softWrap: false,
                style: AppText.codeSmall.copyWith(
                    color: t.danger, height: 1, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }
}

/// Program output. With [followEnd], it scrolls to the last line so the
/// prompt of a `read` stays visible above the input field.
class _ConsoleOutput extends StatefulWidget {
  final String output;
  final bool followEnd;

  const _ConsoleOutput({required this.output, this.followEnd = false});

  @override
  State<_ConsoleOutput> createState() => _ConsoleOutputState();
}

class _ConsoleOutputState extends State<_ConsoleOutput> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  @override
  void didUpdateWidget(_ConsoleOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.output != widget.output) _scrollToEnd();
  }

  void _scrollToEnd() {
    if (!widget.followEnd) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SizedBox(
        width: double.infinity,
        child: SelectableText(
          widget.output,
          style: AppText.code.copyWith(
              fontSize: 13, height: 20 / 13, color: context.tokens.ink),
        ),
      ),
    );
  }
}

/// Line the user types for the `read` the program is waiting on.
class _ConsoleInputField extends StatefulWidget {
  final ValueChanged<String> onSubmit;

  const _ConsoleInputField({required this.onSubmit});

  @override
  State<_ConsoleInputField> createState() => _ConsoleInputFieldState();
}

class _ConsoleInputFieldState extends State<_ConsoleInputField> {
  final _controller = TextEditingController();

  void _submit() {
    widget.onSubmit(_controller.text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: t.surface2,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: t.lineStrong),
      ),
      child: Row(children: [
        Icon(AppIcons.chevronRight, size: 16, color: t.voltText),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            key: const ValueKey('console-input'),
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _submit(),
            style: AppText.code.copyWith(fontSize: 13, color: t.ink),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: 'O programa espera uma entrada',
              hintStyle: AppText.caption.copyWith(color: t.inkMuted),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Enviar entrada',
          icon: Icon(AppIcons.send, size: 18, color: t.voltText),
          onPressed: _submit,
        ),
      ]),
    );
  }
}
