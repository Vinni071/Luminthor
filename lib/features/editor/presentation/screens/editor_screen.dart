import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/core/errors/error_reporter.dart';
import 'package:luminthor/features/editor/domain/lumi_keyboard_shortcuts.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/ast_tab.dart';
import 'package:luminthor/features/editor/presentation/widgets/debugger_tab.dart';
import 'package:luminthor/features/editor/presentation/widgets/editor_app_bar.dart';
import 'package:luminthor/features/editor/presentation/widgets/editor_sheets.dart';
import 'package:luminthor/features/editor/presentation/widgets/editor_tab.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_controller.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_keyboard_toolbar.dart';
import 'package:luminthor/features/editor/presentation/widgets/tokens_tab.dart';
import 'package:luminthor/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/features/workspace/data/datasources/workspace_file_service.dart';
import 'package:luminthor/features/workspace/presentation/viewmodels/workspace_view_model.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final bool fromLearning;
  const EditorScreen({super.key, this.fromLearning = false});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final LumiCodeController _codeController;
  late final FocusNode _codeFocusNode;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _codeController = LumiCodeController(text: ref.read(editorProvider).source);
    _codeFocusNode = FocusNode()..addListener(_refreshEditorFocus);
    _tabController =
        TabController(length: EditorPanel.values.length, vsync: this)
          ..addListener(_refreshSelectedTab);

    // Keep the editor text in sync when the source is replaced from outside
    // the editor (opening a document or a template). Typing is a no-op here
    // because the controller already holds the new text.
    ref.listenManual(editorProvider.select((s) => s.source), (_, source) {
      if (_codeController.text != source) _codeController.text = source;
    });

    // Automatically navigate to debugger tab when debugger starts
    ref.listenManual(editorProvider, (previous, next) {
      if (next.isDebugging && previous?.isDebugging != true) {
        _tabController.animateTo(EditorPanel.trace.index);
      }
    });
  }

  void _refreshSelectedTab() {
    if (_tabController.index != EditorPanel.code.index) {
      _codeFocusNode.unfocus();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _refreshEditorFocus() {
    if (mounted) setState(() {});
  }

  void _insertShortcut(LumiKeyboardShortcut shortcut) {
    if (ref.read(editorProvider).isDebugging) return;
    _codeController.insertText(shortcut.text, suffix: shortcut.suffix);
    ref.read(editorProvider.notifier).updateSource(_codeController.text);
    _codeFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _tabController.removeListener(_refreshSelectedTab);
    _tabController.dispose();
    _codeFocusNode.removeListener(_refreshEditorFocus);
    _codeFocusNode.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _runCompilation() async {
    // The keyboard covers the console, where the result appears.
    _codeFocusNode.unfocus();
    await ref.read(editorProvider.notifier).runCompilation();
    if (!mounted) return;

    final result = ref.read(editorProvider).compileResult;
    if (result == null) return;
    if (result.awaitingInput) {
      _tabController.animateTo(EditorPanel.code.index);
      _showStatus(AppIcons.terminal,
          'O programa está esperando uma entrada. Digite no console.');
      return;
    }
    // The console already tells the result in the code tab.
    if (_tabController.index == EditorPanel.code.index) return;
    result.success
        ? _showStatus(AppIcons.check, 'Compilação concluída com sucesso!')
        : _showStatus(AppIcons.triangleAlert,
            'A compilação falhou. Verifique os diagnósticos.');
  }

  void _showStatus(IconData icon, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Row(children: [
          Icon(icon, size: 18, color: context.tokens.bg),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ]),
      ));
  }

  Future<void> _exportFile() async {
    if (_exporting) return;
    _exporting = true;
    try {
      final name =
          ref.read(workspaceProvider).activeDocument?.name ?? 'Editor.lumi';
      final exported = await ref.read(workspaceFileServiceProvider).export(
            name: name,
            source: ref.read(editorProvider).source,
          );
      if (mounted && exported) {
        _showStatus(AppIcons.check, 'Arquivo exportado com sucesso.');
      }
    } catch (error, stack) {
      reportError('Falha ao exportar arquivo', error, stack);
      if (mounted) {
        _showStatus(AppIcons.triangleAlert,
            'Não foi possível exportar o arquivo. Tente novamente.');
      }
    } finally {
      _exporting = false;
    }
  }

  void _showTemplateSheet() {
    _codeFocusNode.unfocus();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => TemplatePickerSheet(
        onSelected: (template) {
          _openTemplate(template);
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  void _openTemplate(CodeTemplate template) {
    ref.read(editorProvider.notifier).createDocument(
          name: template.fileName,
          source: template.code,
          origin: DocumentOrigin.template(template.title),
        );
    _tabController.animateTo(EditorPanel.code.index);
  }

  void _showSearchSheet() {
    _codeFocusNode.unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          SourceSearchSheet(source: ref.read(editorProvider).source),
    );
  }

  void _goBack() {
    if (widget.fromLearning && context.canPop()) {
      context.pop();
    } else {
      context.go(widget.fromLearning ? AppRoutes.learning : AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The screen only reacts to these fields; the tabs watch the rest.
    final isLoading = ref.watch(editorProvider.select((s) => s.isLoading));
    final isDebugging = ref.watch(editorProvider.select((s) => s.isDebugging));
    final fileName =
        ref.watch(workspaceProvider.select((w) => w.activeDocument?.name)) ??
            'Editor.lumi';
    final saveFailed = ref.watch(workspaceSaveFailedProvider);
    final fontSize = ref.watch(settingsProvider.select((s) => s.fontSize));
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final wantsKeyboardShortcuts = keyboardVisible &&
        _codeFocusNode.hasFocus &&
        _tabController.index == EditorPanel.code.index &&
        !isDebugging;

    return Scaffold(
      // Each panel keeps clear of the system bar at the bottom by itself.
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(builder: (context, constraints) {
          // Scaffold has already removed the keyboard from these constraints.
          final compact = constraints.maxHeight < 360;
          final lineHeight =
              MediaQuery.textScalerOf(context).scale(fontSize) * 22 / 14;
          // Keep two code lines visible; shortcuts yield to the editor when
          // the keyboard or a larger font leaves too little room.
          final showKeyboardShortcuts = wantsKeyboardShortcuts &&
              constraints.maxHeight >=
                  LumiKeyboardToolbar.heightFor(compact: compact) +
                      lineHeight * 2 +
                      20;
          return Column(children: [
            if (!(compact && keyboardVisible)) ...[
              EditorAppBar(
                fileName: fileName,
                saveFailed: saveFailed,
                backTooltip:
                    widget.fromLearning ? 'Voltar à aula' : 'Voltar à Home',
                isLoading: isLoading,
                onBack: _goBack,
                onExecute: _runCompilation,
                onSearch: _showSearchSheet,
                onTemplates: _showTemplateSheet,
                onExport: _exportFile,
                onSettings: () => context.push(AppRoutes.settings),
              ),
              EditorTabs(controller: _tabController),
            ],
            Expanded(
              // Hiding the bars around it must preserve the editor's state and
              // its active connection to the keyboard.
              key: const ValueKey('editor-workspace'),
              child: TabBarView(
                controller: _tabController,
                children: [
                  EditorTab(
                    codeController: _codeController,
                    focusNode: _codeFocusNode,
                    keyboardVisible: keyboardVisible,
                  ),
                  const TokensTab(),
                  const AstTab(),
                  const DebuggerTab(),
                ],
              ),
            ),
            if (showKeyboardShortcuts)
              LumiKeyboardToolbar(
                compact: compact,
                onInsert: _insertShortcut,
                onDismiss: _codeFocusNode.unfocus,
              ),
          ]);
        }),
      ),
    );
  }
}
