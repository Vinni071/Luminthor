import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';

/// Editor panels, in tab order.
enum EditorPanel {
  code('Editor'),
  tokens('Tokens'),
  ast('AST'),
  trace('Trace');

  final String label;

  const EditorPanel(this.label);
}

enum _MenuAction { search, templates, export, settings }

/// File name, tools and the Executar button.
class EditorAppBar extends StatelessWidget {
  final String fileName;

  /// The latest edits could not be written to disk.
  final bool saveFailed;
  final String backTooltip;
  final bool isLoading;
  final VoidCallback onBack;
  final VoidCallback onExecute;
  final VoidCallback onSearch;
  final VoidCallback onTemplates;
  final VoidCallback onExport;
  final VoidCallback onSettings;

  const EditorAppBar({
    super.key,
    required this.fileName,
    required this.saveFailed,
    required this.backTooltip,
    required this.isLoading,
    required this.onBack,
    required this.onExecute,
    required this.onSearch,
    required this.onTemplates,
    required this.onExport,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LayoutBuilder(builder: (context, constraints) {
        // Narrow phones keep the file name readable and move search away.
        final narrow = constraints.maxWidth < 360;
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 6, 12, 4),
          child: Row(children: [
            IconButton(
                tooltip: backTooltip,
                onPressed: onBack,
                icon: const Icon(AppIcons.chevronLeft, size: 24)),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label),
                    Text(saveFailed ? 'Não salvo · Lumi' : 'Salvo · Lumi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                            color: saveFailed ? t.danger : t.inkMuted)),
                  ]),
            ),
            if (!narrow)
              IconButton(
                  tooltip: 'Buscar',
                  onPressed: onSearch,
                  icon: const Icon(AppIcons.search)),
            PopupMenuButton<_MenuAction>(
              tooltip: 'Mais opções',
              icon: const Icon(AppIcons.ellipsisVertical),
              position: PopupMenuPosition.under,
              onSelected: (action) => switch (action) {
                _MenuAction.search => onSearch(),
                _MenuAction.templates => onTemplates(),
                _MenuAction.export => onExport(),
                _MenuAction.settings => onSettings(),
              },
              itemBuilder: (_) => [
                if (narrow)
                  _menuItem(_MenuAction.search, AppIcons.search, 'Buscar'),
                _menuItem(
                    _MenuAction.templates, AppIcons.layoutGrid, 'Modelos'),
                _menuItem(
                    _MenuAction.export, AppIcons.download, 'Exportar arquivo'),
                _menuItem(_MenuAction.settings, AppIcons.slidersHorizontal,
                    'Configurações'),
              ],
            ),
            const SizedBox(width: 2),
            // Makes up for the step below, so the face lines up with the icons.
            Padding(
              padding: const EdgeInsets.only(top: AppPress.depth),
              child: AppButton(
                  key: const ValueKey('editor-execute'),
                  label: 'Executar',
                  icon: AppIcons.playFilled,
                  small: true,
                  busy: isLoading,
                  onPressed: onExecute),
            ),
          ]),
        );
      }),
    );
  }

  PopupMenuItem<_MenuAction> _menuItem(
          _MenuAction action, IconData icon, String label) =>
      PopupMenuItem(
        value: action,
        child: Row(children: [
          Icon(icon, size: 18),
          const SizedBox(width: 12),
          Flexible(child: Text(label)),
        ]),
      );
}

/// Switches between the code and what the compiler made of it.
class EditorTabs extends StatelessWidget {
  final TabController controller;

  const EditorTabs({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return TabBar(
      key: const ValueKey('editor-tabs'),
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 12),
      labelColor: t.ink,
      unselectedLabelColor: t.inkMuted,
      labelStyle: AppText.label.copyWith(fontSize: 13),
      unselectedLabelStyle: AppText.label.copyWith(fontSize: 13),
      indicatorColor: t.volt,
      indicatorWeight: 2,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: t.line,
      overlayColor: WidgetStatePropertyAll(t.ink.withValues(alpha: .06)),
      tabs: [
        for (final panel in EditorPanel.values)
          Tab(height: 42, text: panel.label),
      ],
    );
  }
}
