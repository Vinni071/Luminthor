import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/presentation/viewmodels/learning_view_model.dart';
import 'package:luminthor/features/learning/presentation/widgets/learning_stats.dart';
import 'package:luminthor/features/learning/presentation/widgets/lesson_path.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

/// The Lumi trail: a path of lessons scrolling under a glass header.
///
/// It has no scaffold of its own; it fills a tab of the Home.
class LearningView extends ConsumerStatefulWidget {
  const LearningView({super.key});

  @override
  ConsumerState<LearningView> createState() => _LearningViewState();
}

class _LearningViewState extends ConsumerState<LearningView> {
  final _scrollController = ScrollController();
  final _moduleKeys =
      List.generate(LearningPath.modules.length, (_) => GlobalKey());
  final _nextLessonKey = GlobalKey();

  double get _headerHeight =>
      MediaQuery.paddingOf(context).top + _TrailHeader.contentHeight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToNextLesson(animated: false));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _open(LumiLesson lesson) {
    if (!ref.read(learningProvider).isUnlocked(lesson)) {
      final previous =
          LearningPath.lessons[LearningPath.lessons.indexOf(lesson) - 1];
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content:
                Text('Conclua “${previous.title}” para liberar esta aula.')));
      return;
    }
    context.push(AppRoutes.lessonLocation(lesson.id));
  }

  void _scrollToNextLesson({required bool animated}) {
    // The middle of what is left visible between the header and the bar.
    _scrollTo(_nextLessonKey, alignment: .5, animated: animated);
  }

  void _scrollTo(GlobalKey key,
      {required double alignment, bool animated = true}) {
    final target = key.currentContext?.findRenderObject();
    if (!mounted || target == null || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final revealed = RenderAbstractViewport.of(target)
        .getOffsetToReveal(target, alignment)
        .offset;
    // At the top, stop below the glass header instead of behind it.
    final offset = (revealed - (1 - alignment * 2) * (_headerHeight + 12))
        .clamp(0.0, position.maxScrollExtent);
    if (animated && !MediaQuery.disableAnimationsOf(context)) {
      position.animateTo(offset,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    } else {
      position.jumpTo(offset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(learningProvider);
    ref.listen(learningProvider.select((p) => p.nextLesson), (_, __) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _scrollToNextLesson(animated: true));
    });
    return Stack(children: [
      Positioned.fill(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(16, _headerHeight + 20, 16,
              MediaQuery.paddingOf(context).bottom + AppSpace.s5),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < LearningPath.modules.length; i++)
                      ..._module(progress, i),
                    _TrailEnd(complete: progress.nextLesson == null),
                  ]),
            ),
          ),
        ),
      ),
      // One pixel above the screen, which hides the rim of the top edge.
      Positioned(
        left: 0,
        right: 0,
        top: -1,
        child: _TrailHeader(
          progress: progress,
          onSelectModule: (index) =>
              _scrollTo(_moduleKeys[index], alignment: 0),
        ),
      ),
    ]);
  }

  List<Widget> _module(LearningProgress progress, int index) => [
        ModuleBanner(key: _moduleKeys[index], index: index, progress: progress),
        const SizedBox(height: 10),
        for (final lesson in LearningPath.modules[index].lessons)
          KeyedSubtree(
            key: ValueKey('lesson-${lesson.id}'),
            child: LessonNode(
              key: lesson == progress.nextLesson ? _nextLessonKey : null,
              lesson: lesson,
              progress: progress,
              leftSide: LearningPath.lessons.indexOf(lesson).isEven,
              onTap: () => _open(lesson),
            ),
          ),
        const SizedBox(height: 18),
      ];
}

/// Fixed glass header: title, stats and a shortcut to each module.
class _TrailHeader extends StatelessWidget {
  static const _titleHeight = 50.0;
  static const _stripHeight = 46.0;

  /// Constant, so the trail knows where to start. The text inside is clamped.
  static const contentHeight = 6 + _titleHeight + 10 + _stripHeight + 14;

  final LearningProgress progress;
  final ValueChanged<int> onSelectModule;

  const _TrailHeader({required this.progress, required this.onSelectModule});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final insets = MediaQuery.paddingOf(context);
    return LiquidGlass(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16 + insets.left, insets.top + 7, 16 + insets.right, 14),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(children: [
                SizedBox(
                  height: _titleHeight,
                  child: Row(children: [
                    Expanded(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${progress.completed.length} DE '
                                '${LearningPath.lessons.length} AULAS',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.overline
                                    .copyWith(color: t.inkMuted)),
                            Semantics(
                              header: true,
                              child: const Text('Trilha Lumi',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.title),
                            ),
                          ]),
                    ),
                    const SizedBox(width: 8),
                    LearningStats(progress: progress),
                  ]),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: _stripHeight,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0;
                            i < LearningPath.modules.length;
                            i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _ModuleShortcut(
                                index: i,
                                progress: progress,
                                onTap: () => onSelectModule(i)),
                          ),
                        ],
                      ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleShortcut extends StatelessWidget {
  final int index;
  final LearningProgress progress;
  final VoidCallback onTap;

  const _ModuleShortcut({
    required this.index,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final module = LearningPath.modules[index];
    final done = module.lessons.where(progress.isCompleted).length;
    final total = module.lessons.length;
    final current = module.lessons.contains(progress.nextLesson);
    return Semantics(
      button: true,
      selected: current,
      label: 'Módulo ${index + 1}, ${module.title}: $done de $total aulas',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: current ? t.voltSoft : t.glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: current ? t.volt : t.line),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            // Balances the blank space that the line of text has on top.
            padding: const EdgeInsets.only(bottom: 3),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('M${index + 1}',
                  style: AppText.overline.copyWith(
                      letterSpacing: 0,
                      color: done > 0 || current ? t.ink : t.inkMuted)),
              const SizedBox(height: 5),
              SizedBox(
                width: 26,
                height: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(value: done / total),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _TrailEnd extends StatelessWidget {
  final bool complete;

  const _TrailEnd({required this.complete});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(children: [
        Icon(AppIcons.trophy,
            color: complete ? t.voltText : t.inkSubtle, size: 28),
        const SizedBox(height: 10),
        Text(complete ? 'Trilha concluída' : 'A linha de chegada',
            textAlign: TextAlign.center, style: AppText.heading),
        const SizedBox(height: 4),
        Text(
            complete
                ? 'Toque em uma aula para revisar e continue criando com Lumi.'
                : '${LearningPath.lessons.length} aulas e '
                    '${LearningPath.modules.length} conquistas até aqui.',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: t.inkMuted)),
      ]),
    );
  }
}
