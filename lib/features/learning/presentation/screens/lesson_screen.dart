import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/presentation/viewmodels/learning_view_model.dart';
import 'package:luminthor/features/learning/presentation/widgets/lesson_result_panel.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/lumi_code_view.dart';
import 'package:luminthor/shared/widgets/press_surface.dart';

class LessonScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const LessonScreen({super.key, required this.lessonId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  int? _answer;
  bool? _correct;
  bool _saving = false;
  String? _saveError;

  @override
  void didUpdateWidget(covariant LessonScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId) {
      _answer = null;
      _correct = null;
      _saving = false;
      _saveError = null;
    }
  }

  void _practice(LumiLesson lesson) {
    // Reopening keeps the learner's previous edits to the lesson code.
    ref.read(editorProvider.notifier).openOrCreateDocument(
        name: '${lesson.id}.lumi',
        source: lesson.code,
        origin: DocumentOrigin.lesson(lesson.id));
    context.push(AppRoutes.editorLocation(fromLearning: true));
  }

  void _selectAnswer(int index) => setState(() {
        _answer = index;
        _correct = null;
      });

  Future<void> _checkAnswer(LumiLesson lesson) async {
    if (_answer == null || _saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final correct = await ref
          .read(learningProvider.notifier)
          .submitAnswer(lesson, _answer!);
      if (mounted) setState(() => _correct = correct);
    } catch (_) {
      if (mounted) {
        setState(() => _saveError =
            'Não foi possível salvar seu progresso. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next(LumiLesson lesson) {
    final index = LearningPath.lessons.indexOf(lesson);
    if (index + 1 < LearningPath.lessons.length) {
      context.pushReplacement(
          AppRoutes.lessonLocation(LearningPath.lessons[index + 1].id));
    } else {
      context.go(AppRoutes.learning);
    }
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.learning);

  @override
  Widget build(BuildContext context) {
    final lesson = LearningPath.lessonById(widget.lessonId);
    final progress = ref.watch(learningProvider);
    final unlocked = lesson != null && progress.isUnlocked(lesson);
    final correct = _correct;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _LessonTopBar(progress: progress, onClose: _back),
          Expanded(
            child: unlocked
                ? _content(lesson, progress)
                : _Unavailable(
                    message: lesson == null
                        ? 'Esta aula não foi encontrada.'
                        : 'Conclua a etapa anterior para abrir esta aula.'),
          ),
          if (unlocked && correct != null)
            LessonResultPanel(
              correct: correct,
              feedback: lesson.feedback,
              lastLesson: lesson == LearningPath.lessons.last,
              onNext: () => _next(lesson),
            ),
        ]),
      ),
    );
  }

  Widget _content(LumiLesson lesson, LearningProgress progress) {
    final t = context.tokens;
    final locked = _saving || _correct == true;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: ValueKey('lesson-content-${lesson.id}'),
          padding: EdgeInsets.fromLTRB(
              16, 4, 16, AppSpace.s5 + (_correct == null ? _bottomInset : 0)),
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              lesson.isProject
                  ? const AppBadge('Projeto',
                      icon: AppIcons.trophy, tone: BadgeTone.volt)
                  : const AppBadge('Aula',
                      icon: AppIcons.bookOpen, tone: BadgeTone.volt),
              AppBadge('${lesson.minutes} min', icon: AppIcons.clock),
              AppBadge('+${lesson.xp} raios', icon: AppIcons.zapFilled),
              if (progress.isCompleted(lesson))
                const AppBadge('Concluída',
                    icon: AppIcons.check, tone: BadgeTone.success),
            ]),
            const SizedBox(height: AppSpace.s3),
            Semantics(
                header: true,
                child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: ScreenTitle.maxTextScale,
                    child: Text(lesson.title, style: AppText.display))),
            const SizedBox(height: AppSpace.s3),
            Text(lesson.explanation,
                style: AppText.body.copyWith(height: 24 / 15)),
            const SizedBox(height: AppSpace.s4),
            const SectionHeading('Veja em Lumi'),
            AppCard(child: LumiCodeView(lesson.code, showLineNumbers: true)),
            const SizedBox(height: AppSpace.s3),
            const GroupLabel('Saída esperada'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: t.surface2,
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              child: SelectableText(lesson.output,
                  style: AppText.code.copyWith(color: t.ink)),
            ),
            const SizedBox(height: AppSpace.s5),
            const SectionHeading('Agora é com você'),
            Text(lesson.challenge,
                style: AppText.body.copyWith(height: 24 / 15)),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              key: const ValueKey('practice-lesson'),
              kind: AppButtonKind.secondary,
              icon: AppIcons.terminal,
              label: 'Praticar no editor',
              onPressed: () => _practice(lesson),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
                'Seu exercício fica salvo em Arquivos. Volte para esta aula depois de experimentar.',
                style: AppText.caption.copyWith(color: t.inkMuted)),
            const SizedBox(height: AppSpace.s6),
            const Align(
              alignment: Alignment.centerLeft,
              child: AppBadge('Confira sua descoberta',
                  icon: AppIcons.zapFilled, tone: BadgeTone.volt),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(lesson.question,
                style: AppText.title.copyWith(fontSize: 20, height: 27 / 20)),
            const SizedBox(height: AppSpace.s4),
            for (var i = 0; i < lesson.answers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AnswerOption(
                  key: ValueKey('answer-$i'),
                  text: lesson.answers[i],
                  selected: _answer == i,
                  onTap: locked ? null : () => _selectAnswer(i),
                ),
              ),
            if (_saveError != null) ...[
              const SizedBox(height: AppSpace.s2),
              Text(_saveError!, style: AppText.body.copyWith(color: t.danger)),
            ],
            if (_correct != true) ...[
              const SizedBox(height: AppSpace.s3),
              AppButton(
                key: const ValueKey('check-answer'),
                label: _saving ? 'Salvando…' : 'Conferir resposta',
                busy: _saving,
                onPressed: _answer == null ? null : () => _checkAnswer(lesson),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double get _bottomInset => MediaQuery.paddingOf(context).bottom;
}

/// Close button and how far the learner is in the trail.
class _LessonTopBar extends StatelessWidget {
  final LearningProgress progress;
  final VoidCallback onClose;

  const _LessonTopBar({required this.progress, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final done = progress.completed.length;
    final total = LearningPath.lessons.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 16, 8),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Row(children: [
            IconButton(
                tooltip: 'Voltar à trilha',
                onPressed: onClose,
                icon: const Icon(AppIcons.x, size: 22)),
            const SizedBox(width: 6),
            Expanded(
              child: AppProgressBar(
                  value: progress.fraction,
                  height: 14,
                  semanticsLabel: 'Progresso da trilha: $done de $total aulas'),
            ),
            const SizedBox(width: 14),
            Icon(AppIcons.zapFilled, size: 16, color: t.voltText),
            const SizedBox(width: 4),
            Semantics(
              label: '${progress.xp} raios de experiência',
              excludeSemantics: true,
              child: Text('${progress.xp}',
                  style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _AnswerOption extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  const _AnswerOption({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  /// Answers with code read better in the code font.
  bool get _isCode => RegExp(r'[;={}<>]|\w\(|^//').hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PressSurface(
      onTap: onTap,
      selected: selected,
      color: selected ? t.voltSoft : t.surface,
      stepColor: selected ? t.voltPress : t.pressNeutral,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: selected ? t.volt : t.lineStrong, width: 1.5),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(text,
            style: (_isCode ? AppText.code : AppText.body)
                .copyWith(color: t.ink, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  final String message;

  const _Unavailable({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const IconTile(AppIcons.lock, size: 64),
          const SizedBox(height: AppSpace.s4),
          Text(message, textAlign: TextAlign.center, style: AppText.heading),
          const SizedBox(height: AppSpace.s4),
          AppButton(
              label: 'Ver minha trilha',
              onPressed: () => context.go(AppRoutes.learning)),
        ]),
      ),
    );
  }
}
