import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/domain/entities/learning_progress.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';
import 'package:luminthor/shared/widgets/press_surface.dart';

/// Banner that opens a module of the trail.
class ModuleBanner extends StatelessWidget {
  final int index;
  final LearningProgress progress;

  const ModuleBanner({super.key, required this.index, required this.progress});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final module = LearningPath.modules[index];
    final done = module.lessons.where(progress.isCompleted).length;
    final total = module.lessons.length;
    final complete = done == total;
    final current = module.lessons.contains(progress.nextLesson);
    final (color, ink, side, step, icon, status) = complete
        ? (
            t.surface,
            t.ink,
            BorderSide(color: t.success, width: 1.5),
            null,
            AppIcons.circleCheck,
            'Concluído · ${module.badge}'
          )
        : current
            ? (
                t.volt,
                t.onVolt,
                BorderSide.none,
                t.voltPress,
                AppIcons.bookOpen,
                'Aula ${done + 1} de $total · ${module.subtitle}'
              )
            : (
                t.surface2,
                t.inkMuted,
                BorderSide.none,
                t.pressNeutral,
                AppIcons.lock,
                'Conclua o módulo anterior'
              );
    return Container(
      margin: const EdgeInsets.only(bottom: AppPress.depth),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: ShapeDecoration(
        color: color,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg), side: side),
        shadows: [
          if (step != null)
            BoxShadow(color: step, offset: const Offset(0, AppPress.depth)),
        ],
      ),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('MÓDULO ${index + 1}',
                style: AppText.overline.copyWith(color: ink)),
            Semantics(
              header: true,
              child: Text(module.title,
                  style: AppText.heading.copyWith(color: ink)),
            ),
            Text(status, style: AppText.caption.copyWith(color: ink)),
          ]),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 26, color: complete ? t.success : ink),
      ]),
    );
  }
}

/// One lesson of the trail: a raised button and its title beside it.
///
/// Lessons alternate sides, and the one to do next carries a glass balloon.
class LessonNode extends StatelessWidget {
  static const _size = Size(72, 66);
  static const _depth = 6.0;

  final LumiLesson lesson;
  final LearningProgress progress;
  final bool leftSide;
  final VoidCallback onTap;

  const LessonNode({
    super.key,
    required this.lesson,
    required this.progress,
    required this.leftSide,
    required this.onTap,
  });

  bool get _done => progress.isCompleted(lesson);
  bool get _current => lesson == progress.nextLesson;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final status = _done
        ? 'concluída'
        : _current
            ? 'próxima aula'
            : 'bloqueada';
    final button = Semantics(
      label: '${lesson.title}, $status',
      child: PressSurface(
        key: _current ? const ValueKey('continue-learning') : null,
        onTap: onTap,
        depth: _depth,
        color: _done || _current ? t.volt : t.surface3,
        stepColor: _done || _current ? t.voltPress : t.surface2,
        // Projects close a module and look like a trophy stand.
        shape: lesson.isProject
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg))
            : const OvalBorder(),
        child: SizedBox.fromSize(
          size: _size,
          child: Icon(
              _done
                  ? AppIcons.check
                  : _current
                      ? AppIcons.zapFilled
                      : lesson.isProject
                          ? AppIcons.trophy
                          : AppIcons.lock,
              size: 28,
              color: _done || _current ? t.onVolt : t.inkSubtle),
        ),
      ),
    );
    final label = Expanded(
      flex: 2,
      child: Container(
        // Level with the icon, which sits on the face of the button, or with
        // the ring of the current lesson, and clear of it.
        padding: EdgeInsets.only(
            left: _current && leftSide ? 10 : 0,
            right: _current && !leftSide ? 10 : 0,
            bottom: _current ? 0 : _depth),
        alignment: leftSide ? Alignment.centerLeft : Alignment.centerRight,
        child: _current
            ? _StartBalloon(title: lesson.title, onTap: onTap)
            : ExcludeSemantics(
                child: Text(lesson.title,
                    textAlign: leftSide ? TextAlign.left : TextAlign.right,
                    style: AppText.caption.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: t.inkMuted)),
              ),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _current ? 17 : 11),
      // The names share the row with the path, so they stop growing before
      // they would break inside words.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(children: [
          if (leftSide) const Spacer() else label,
          if (!leftSide) const SizedBox(width: 16),
          _current ? _ring(t, button) : button,
          if (leftSide) const SizedBox(width: 16),
          if (leftSide) label else const Spacer(),
        ]),
      ),
    );
  }

  /// Circles the whole button, step included, at the same distance all around.
  Widget _ring(AppTokens t, Widget button) {
    const reach = 12.0;
    final side = BorderSide(color: t.voltSoft, width: 4);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        left: -reach,
        top: -reach,
        right: -reach,
        bottom: -reach,
        child: DecoratedBox(
          key: const ValueKey('current-lesson-ring'),
          decoration: ShapeDecoration(
            shape: lesson.isProject
                ? RoundedRectangleBorder(
                    side: side,
                    borderRadius: BorderRadius.circular(AppRadius.lg + reach))
                : CircleBorder(side: side),
          ),
        ),
      ),
      button,
    ]);
  }
}

class _StartBalloon extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _StartBalloon({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = BorderRadius.circular(AppRadius.md);
    return ExcludeSemantics(
      child: InkWell(
        onTap: onTap,
        canRequestFocus: false,
        borderRadius: radius,
        child: CustomPaint(
          painter: GlassSurfacePainter(
              tokens: t,
              radius: radius,
              fill: Color.alphaBlend(t.glassTintVolt, t.glassFill)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('COMEÇAR',
                      style: AppText.overline.copyWith(color: t.voltText)),
                  Text(title,
                      textWidthBasis: TextWidthBasis.longestLine,
                      style: AppText.label.copyWith(color: t.ink)),
                ]),
          ),
        ),
      ),
    );
  }
}
