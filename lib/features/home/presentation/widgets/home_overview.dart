import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/features/home/presentation/widgets/file_list.dart';
import 'package:luminthor/features/home/presentation/widgets/home_navigation.dart';
import 'package:luminthor/features/home/presentation/widgets/home_section_view.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/domain/entities/learning_progress.dart';
import 'package:luminthor/features/learning/presentation/widgets/learning_stats.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/press_surface.dart';

/// First tab: start something new, resume the trail or reopen a file.
class HomeOverview extends StatelessWidget {
  final List<WorkspaceDocument> documents;
  final LearningProgress progress;
  final bool opening;

  /// The sidebar already shows the brand and the guide on wide windows.
  final bool desktop;
  final VoidCallback onNewFile;
  final VoidCallback onImportFile;
  final ValueChanged<WorkspaceDocument> onOpen;
  final ValueChanged<HomeSection> onSelect;

  /// Null means the trail is complete.
  final ValueChanged<LumiLesson?> onContinueLearning;
  final VoidCallback onShowGuide;

  const HomeOverview({
    super.key,
    required this.documents,
    required this.progress,
    required this.opening,
    required this.desktop,
    required this.onNewFile,
    required this.onImportFile,
    required this.onOpen,
    required this.onSelect,
    required this.onContinueLearning,
    required this.onShowGuide,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final recent = documents.take(HomeFilter.overviewLimit).toList();
    final stats = LearningStats(progress: progress);
    final start = [
      _NewFileCard(onTap: onNewFile),
      const SizedBox(height: AppSpace.s3),
      _QuickActions(
          opening: opening,
          onImportFile: onImportFile,
          onTemplates: () => onSelect(HomeSection.templates)),
    ];
    final continueLearning = _ContinueCard(
        progress: progress,
        onContinue: () => onContinueLearning(progress.nextLesson));
    return HomeSectionView(
      key: const ValueKey('home-section-0'),
      children: [
        if (!desktop)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.s3,
              children: [const LuminthorBrand(), stats],
            ),
          ),
        const SizedBox(height: AppSpace.s2),
        Row(children: [
          Expanded(
            child: Semantics(
              header: true,
              child: const Text('Olá!', style: AppText.display),
            ),
          ),
          if (desktop) stats,
        ]),
        Text('O que vamos programar hoje?',
            style: AppText.body.copyWith(color: t.inkMuted)),
        const SizedBox(height: AppSpace.s5),
        LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...start,
                  const SizedBox(height: AppSpace.s5),
                  continueLearning,
                ]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 5, child: Column(children: start)),
            const SizedBox(width: AppSpace.s4),
            Expanded(flex: 4, child: continueLearning),
          ]);
        }),
        const SizedBox(height: AppSpace.s4),
        SectionHeading('Recentes',
            trailing: recent.isEmpty
                ? null
                : TextButton(
                    onPressed: () => onSelect(HomeSection.files),
                    // Ends at the edge of the cards below.
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: AppSpace.s3)),
                    child: const Text('Ver todos'))),
        const SizedBox(height: AppSpace.s1),
        if (recent.isEmpty)
          const NoFilesCard()
        else
          FileList(documents: recent, onOpen: onOpen),
        if (!desktop) ...[
          const SizedBox(height: AppSpace.s4),
          Center(
            child: TextButton.icon(
              onPressed: onShowGuide,
              style: TextButton.styleFrom(foregroundColor: t.inkMuted),
              icon: const Icon(AppIcons.info, size: 18),
              label: const Text('Como funciona'),
            ),
          ),
        ],
      ],
    );
  }
}

class _NewFileCard extends StatelessWidget {
  final VoidCallback onTap;

  const _NewFileCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PressSurface(
      key: const ValueKey('hero-new-file'),
      onTap: onTap,
      color: t.volt,
      stepColor: t.voltPress,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s4),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: t.onVolt,
                borderRadius: BorderRadius.circular(AppRadius.md)),
            child: Icon(AppIcons.plus, color: t.volt),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Novo arquivo',
                  style: AppText.heading
                      .copyWith(color: t.onVolt, fontWeight: FontWeight.w700)),
              Text('Comece do zero em Lumi',
                  style: AppText.caption.copyWith(color: t.onVolt)),
            ]),
          ),
          const SizedBox(width: AppSpace.s2),
          RowChevron(size: 24, color: t.onVolt),
        ]),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool opening;
  final VoidCallback onImportFile;
  final VoidCallback onTemplates;

  const _QuickActions({
    required this.opening,
    required this.onImportFile,
    required this.onTemplates,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: _ActionCard(
            icon: opening ? AppIcons.hourglass : AppIcons.folder,
            title: opening ? 'Abrindo…' : 'Abrir',
            subtitle: 'Do dispositivo',
            onTap: opening ? null : onImportFile,
          ),
        ),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: _ActionCard(
            icon: AppIcons.layoutGrid,
            title: 'Templates',
            subtitle: '${EditorTemplates.templates.length} modelos',
            onTap: onTemplates,
          ),
        ),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconTile(icon),
        const SizedBox(height: 18),
        Text(title, style: AppText.label.copyWith(fontSize: 15)),
        Text(subtitle,
            style: AppText.caption.copyWith(color: context.tokens.inkMuted)),
      ]),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final LearningProgress progress;
  final VoidCallback onContinue;

  const _ContinueCard({required this.progress, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final next = progress.nextLesson;
    final module = LearningPath.modules
        .indexWhere((module) => module.lessons.contains(next));
    final done = progress.completed.length;
    final total = LearningPath.lessons.length;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: t.volt,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: t.voltPress,
                      offset: const Offset(0, AppPress.depth)),
                ]),
            child: Icon(next == null ? AppIcons.trophy : AppIcons.zapFilled,
                color: t.onVolt, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  next == null
                      ? 'TRILHA LUMI'
                      : 'MÓDULO ${module + 1} · AULA '
                          '${LearningPath.modules[module].lessons.indexOf(next) + 1}',
                  style: AppText.overline.copyWith(color: t.inkMuted)),
              const SizedBox(height: 2),
              Text(next?.title ?? 'Trilha concluída', style: AppText.heading),
            ]),
          ),
        ]),
        // The step of the circle hangs into this gap, so that the text beside
        // it lines up with the face.
        const SizedBox(height: 14 + AppPress.depth),
        Row(children: [
          Expanded(
            child: AppProgressBar(
                value: progress.fraction,
                semanticsLabel: 'Progresso da trilha: $done de $total aulas'),
          ),
          const SizedBox(width: AppSpace.s3),
          ExcludeSemantics(
            child: Text('$done de $total',
                style: AppText.caption.copyWith(color: t.inkMuted)),
          ),
        ]),
        const SizedBox(height: 14),
        AppButton(
          key: const ValueKey('home-learning'),
          label: next == null
              ? 'Rever a trilha'
              : done == 0
                  ? 'Começar trilha'
                  : 'Continuar aula',
          onPressed: onContinue,
        ),
      ]),
    );
  }
}
