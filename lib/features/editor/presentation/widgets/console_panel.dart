import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_theme.dart';
import 'package:luminthor/app/theme/editor_palette.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/src/rust/errors.dart';

class ConsolePanel extends ConsumerStatefulWidget {
  final double contentHeight;

  const ConsolePanel({super.key, this.contentHeight = 200});

  @override
  ConsumerState<ConsolePanel> createState() => _ConsolePanelState();
}

class _ConsolePanelState extends ConsumerState<ConsolePanel>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  int _activeTab = 0; // 0 = Output (Stdout), 1 = Diagnostics (Errors)
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();

    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: _isExpanded ? 1.0 : 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutCubic,
    );

    ref.listenManual(editorProvider, (previous, next) {
      final result = next.compileResult;
      if (result == null ||
          identical(previous?.compileResult, next.compileResult)) {
        return;
      }

      if (!mounted) return;

      setState(() {
        _isExpanded = true;
        _activeTab = result.errors.isNotEmpty ? 1 : 0;
      });
      _expandController.forward();
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  Widget _buildErrorCard(
      BuildContext context, CompileError error, String source) {
    String typeLabel = '';
    Color typeColor = context.editorColors.error;
    String message = '';
    String? suggestion;
    List<String> expected = [];
    List<String> callStack = [];
    int line = 0;
    int col = 0;

    // Pattern match compile error fields
    if (error is CompileError_LexerError) {
      typeLabel = 'Erro Léxico';
      message = error.message;
      if (error.span != null) {
        line = error.span!.line;
        col = error.span!.column;
      }
    } else if (error is CompileError_ParserError) {
      typeLabel = 'Erro de Sintaxe';
      message = error.message;
      expected = error.expected;
      if (error.span != null) {
        line = error.span!.line;
        col = error.span!.column;
      }
    } else if (error is CompileError_SemanticError) {
      typeLabel = 'Erro Semântico';
      typeColor = context.editorColors.warning;
      message = error.message;
      suggestion = error.suggestion;
      if (error.span != null) {
        line = error.span!.line;
        col = error.span!.column;
      }
    } else if (error is CompileError_RuntimeError) {
      typeLabel = 'Erro de Execução';
      message = error.message;
      callStack = error.callStack;
      if (error.span != null) {
        line = error.span!.line;
        col = error.span!.column;
      }
    }

    // Attempt to extract the erroneous line from the source code for visualization
    String? lineSnippet;
    if (line > 0) {
      final lines = source.split('\n');
      if (line - 1 < lines.length) {
        lineSnippet = lines[line - 1];
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.editorColors.consoleCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: typeColor.withValues(alpha: 0.18),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Type & Coordinates
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: typeColor.withValues(alpha: 0.30)),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(
                    color: typeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              if (line > 0)
                Text(
                  'Linha $line, Coluna $col',
                  style: TextStyle(
                    color: context.editorColors.muted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Message
          Text(
            message,
            style: TextStyle(
              color: context.editorColors.text,
              fontWeight: FontWeight.w600,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Erroneous Code Snippet & Gutter Visualizer
          if (lineSnippet != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.editorColors.console,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: context.editorColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lineSnippet,
                    style: AppTheme.editorTextStyle.copyWith(
                        color: context.editorColors.icon, fontSize: 12),
                  ),
                  // Draw carets under the column index
                  Text(
                    '${' ' * (col > 0 ? col - 1 : 0)}^',
                    style: AppTheme.editorTextStyle.copyWith(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // parser expectation
          if (expected.isNotEmpty) ...[
            Text(
              'Esperado: ${expected.join(", ")}',
              style: TextStyle(
                color: context.editorColors.secondary,
                fontSize: 10,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          // semantic/typo suggestion
          if (suggestion != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.lightbulb_outline,
                    color: context.editorColors.warning, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Dica: $suggestion',
                    style: TextStyle(
                      color: context.editorColors.warning,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // runtime callstack
          if (callStack.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Pilha de Chamadas (Rastreamento):',
              style: TextStyle(
                color: context.editorColors.muted,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            ...callStack.map((frame) => Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 2),
                  child: Text(
                    '↳ em $frame',
                    style: TextStyle(
                      color: context.editorColors.subtle,
                      fontFamily: 'monospace',
                      fontSize: 10,
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(editorProvider);
    final result = state.compileResult;

    final hasErrors = result != null && result.errors.isNotEmpty;
    final outputText = state.visibleOutput;

    return Container(
      decoration: BoxDecoration(
        color: context.editorColors.console,
        border: Border(
          top: BorderSide(color: context.editorColors.divider, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Console Header ──
          GestureDetector(
            onTap: _toggleExpand,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: context.editorColors.consoleHeader,
              ),
              child: Row(
                children: [
                  // Tabs section
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // Output Tab Button
                          _ConsoleTabButton(
                            icon: Icons.terminal,
                            label: 'Saída',
                            isActive: _activeTab == 0,
                            activeColor: context.editorColors.success,
                            onTap: () {
                              setState(() {
                                _activeTab = 0;
                                _isExpanded = true;
                              });
                              _expandController.forward();
                            },
                          ),
                          const SizedBox(width: 6),

                          // Diagnostics Tab Button
                          _ConsoleTabButton(
                            icon: Icons.bug_report,
                            label: 'Diagnósticos',
                            isActive: _activeTab == 1,
                            activeColor: hasErrors
                                ? context.editorColors.error
                                : context.editorColors.secondary,
                            badge: hasErrors ? result.errors.length : null,
                            onTap: () {
                              setState(() {
                                _activeTab = 1;
                                _isExpanded = true;
                              });
                              _expandController.forward();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Expand/collapse chevron
                  AnimatedRotation(
                    turns: _isExpanded ? 0.0 : 0.5,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: context.editorColors.subtle,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Console Content ──
          SizeTransition(
            sizeFactor: _expandAnimation,
            alignment: AlignmentDirectional.topStart,
            child: Container(
              height: widget.contentHeight,
              width: double.infinity,
              color: context.editorColors.console,
              child: _activeTab == 0
                  ? _buildOutputTab(
                      outputText,
                      hasErrors,
                      awaitingInput: state.isAwaitingInput,
                    )
                  : _buildDiagnosticsTab(result?.errors ?? [], state.source),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputTab(
    String output,
    bool hasErrors, {
    required bool awaitingInput,
  }) {
    if (awaitingInput) {
      return Column(
        children: [
          Expanded(child: _ConsoleOutput(output: output, followEnd: true)),
          _ConsoleInputField(
            onSubmit: ref.read(editorProvider.notifier).submitInput,
          ),
        ],
      );
    }

    if (output.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasErrors ? Icons.error_outline : Icons.terminal,
                color: context.editorColors.subtle,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                hasErrors
                    ? 'Erro de compilação. Nenhuma saída produzida.'
                    : 'Nenhuma saída gerada.\nClique em "Execute" para rodar o código.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.editorColors.muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _ConsoleOutput(output: output);
  }

  Widget _buildDiagnosticsTab(List<CompileError> errors, String source) {
    if (errors.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: context.editorColors.success,
              size: 32,
            ),
            const SizedBox(height: 10),
            Text(
              'Tudo limpo! Nenhum erro encontrado.',
              style: TextStyle(
                color: context.editorColors.success,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: errors.length,
      itemBuilder: (context, index) {
        return _buildErrorCard(context, errors[index], source);
      },
    );
  }
}

/// A pill-shaped tab button that follows the editor theme.
class _ConsoleTabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final int? badge;
  final VoidCallback onTap;

  const _ConsoleTabButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive
                  ? activeColor.withValues(alpha: 0.25)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isActive ? activeColor : context.editorColors.subtle,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? context.editorColors.icon
                      : context.editorColors.subtle,
                  letterSpacing: 0,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$badge',
                    style: TextStyle(
                      fontSize: 9,
                      color: context.editorColors.onStatus,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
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
      padding: const EdgeInsets.all(14),
      child: SizedBox(
        width: double.infinity,
        child: SelectableText(
          widget.output,
          style: AppTheme.consoleTextStyle.copyWith(
            color: context.editorColors.success,
            fontSize: 12,
          ),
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
    final colors = context.editorColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: colors.consoleCard,
        border: Border(top: BorderSide(color: colors.divider)),
      ),
      child: Row(
        children: [
          Icon(Icons.keyboard_alt_outlined, size: 16, color: colors.subtle),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const ValueKey('console-input'),
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              style: AppTheme.consoleTextStyle.copyWith(
                color: colors.text,
                fontSize: 12,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'O programa está esperando uma entrada',
                hintStyle: TextStyle(color: colors.muted, fontSize: 12),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Enviar entrada',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.send_rounded, size: 18, color: colors.success),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
