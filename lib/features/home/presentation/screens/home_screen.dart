import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/features/home/presentation/widgets/files_section.dart';
import 'package:luminthor/features/home/presentation/widgets/home_guide_dialog.dart';
import 'package:luminthor/features/home/presentation/widgets/home_navigation.dart';
import 'package:luminthor/features/home/presentation/widgets/home_overview.dart';
import 'package:luminthor/features/home/presentation/widgets/home_section_view.dart';
import 'package:luminthor/features/home/presentation/widgets/new_file_dialog.dart';
import 'package:luminthor/features/home/presentation/widgets/templates_section.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/presentation/viewmodels/learning_view_model.dart';
import 'package:luminthor/features/learning/presentation/widgets/learning_view.dart';
import 'package:luminthor/features/settings/presentation/widgets/settings_content.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/features/workspace/data/datasources/workspace_file_service.dart';
import 'package:luminthor/features/workspace/presentation/viewmodels/workspace_view_model.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

export 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart'
    show HomeSection;

class HomeScreen extends ConsumerStatefulWidget {
  final HomeSection initialSection;

  const HomeScreen({super.key, this.initialSection = HomeSection.home});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// From this width on, a sidebar replaces the floating bar.
  static const _desktopWidth = 1040.0;

  late HomeFilter _filter = HomeFilter(section: widget.initialSection);
  bool _opening = false;

  void _openDocument(WorkspaceDocument document) {
    ref.read(editorProvider.notifier).openDocument(document);
    context.go(AppRoutes.editor);
  }

  void _createAndOpen({
    required String name,
    String source = '',
    String origin = DocumentOrigin.created,
  }) {
    ref
        .read(editorProvider.notifier)
        .createDocument(name: name, source: source, origin: origin);
    context.go(AppRoutes.editor);
  }

  Future<void> _newFile() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const NewFileDialog(),
    );
    if (name == null || !mounted) return;
    _createAndOpen(name: ensureLumiExtension(name));
  }

  Future<void> _importFile() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final imported = await ref.read(workspaceFileServiceProvider).open();
      if (!mounted || imported == null) return;
      _createAndOpen(
          name: imported.name,
          source: imported.source,
          origin: DocumentOrigin.imported);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error is FormatException
                ? 'Não foi possível ler este arquivo. Escolha um arquivo de texto UTF-8 (.lumi ou .txt).'
                : 'Não foi possível abrir o arquivo. Tente novamente.')));
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _useTemplate(CodeTemplate template) => _createAndOpen(
      name: template.fileName,
      source: template.code,
      origin: DocumentOrigin.template(template.title));

  void _continueLearning(LumiLesson? lesson) {
    if (lesson == null) {
      _selectSection(HomeSection.learning);
    } else {
      context.push(AppRoutes.lessonLocation(lesson.id));
    }
  }

  void _showGuide() {
    showDialog<void>(
      context: context,
      builder: (context) => const HomeGuideDialog(),
    );
  }

  void _selectSection(HomeSection section) =>
      setState(() => _filter = _filter.selectSection(section));

  void _search(String text) => setState(() => _filter = _filter.search(text));

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= _desktopWidth;
    final content = _content(desktop);
    return Scaffold(
      // Content scrolls under the glass bar. The scaffold reports the bar's
      // height as bottom padding, which the sections add to their own.
      extendBody: true,
      bottomNavigationBar: desktop
          ? null
          : HomeBottomBar(selected: _filter.section, onSelect: _selectSection),
      floatingActionButton: _filter.section == HomeSection.files
          ? AppFab(tooltip: 'Novo arquivo', onPressed: _newFile)
          : null,
      body: desktop
          ? Row(children: [
              HomeSidebar(
                  selected: _filter.section,
                  onSelect: _selectSection,
                  onShowGuide: _showGuide),
              Expanded(child: content),
            ])
          : content,
    );
  }

  Widget _content(bool desktop) => switch (_filter.section) {
        // Only these sections depend on the documents, so only they rebuild
        // when a file is saved.
        HomeSection.home => Consumer(
            builder: (context, ref, _) => HomeOverview(
              documents:
                  ref.watch(workspaceProvider.select((w) => w.documents)),
              progress: ref.watch(learningProvider),
              opening: _opening,
              desktop: desktop,
              onNewFile: _newFile,
              onImportFile: _importFile,
              onOpen: _openDocument,
              onSelect: _selectSection,
              onContinueLearning: _continueLearning,
              onShowGuide: _showGuide,
            ),
          ),
        HomeSection.files => Consumer(
            builder: (context, ref, _) => FilesSection(
              filter: _filter,
              documents:
                  ref.watch(workspaceProvider.select((w) => w.documents)),
              opening: _opening,
              onSearch: _search,
              onOpen: _openDocument,
              onImportFile: _importFile,
            ),
          ),
        HomeSection.templates => TemplatesSection(
            filter: _filter,
            onSearch: _search,
            onSelectCategory: (category) =>
                setState(() => _filter = _filter.selectCategory(category)),
            onUse: _useTemplate,
          ),
        HomeSection.learning => const LearningView(),
        HomeSection.settings => const HomeSectionView(
            key: ValueKey('home-section-4'),
            children: [ScreenTitle('Configurações'), SettingsContent()],
          ),
      };
}
