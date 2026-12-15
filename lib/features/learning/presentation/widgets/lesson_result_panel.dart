import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';

/// Result of an answer, under the lesson so it never hides the question.
class LessonResultPanel extends StatelessWidget {
  final bool correct;
  final String feedback;

  /// There is no lesson after this one.
  final bool lastLesson;
  final VoidCallback onNext;

  const LessonResultPanel({
    super.key,
    required this.correct,
    required this.feedback,
    required this.lastLesson,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = correct ? t.success : t.danger;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        // Leaves room for the question even with enlarged text.
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
        color: correct ? t.successSoft : t.dangerSoft,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, math.max(16, MediaQuery.paddingOf(context).bottom)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 688),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                        child: Icon(correct ? AppIcons.check : AppIcons.x,
                            color: t.surface, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(correct ? 'Mandou bem!' : 'Ainda não.',
                            style: AppText.heading.copyWith(
                                color: color, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(
                        correct
                            ? lastLesson
                                ? '$feedback Você concluiu a trilha: Criador Lumi!'
                                : feedback
                            : '$feedback Escolha outra resposta e tente de novo.',
                        key: const ValueKey('answer-feedback'),
                        style:
                            AppText.body.copyWith(fontSize: 14, color: t.ink)),
                    if (correct) ...[
                      const SizedBox(height: 14),
                      AppButton(
                        key: const ValueKey('next-lesson'),
                        kind: AppButtonKind.success,
                        label: lastLesson ? 'Ver a trilha' : 'Continuar',
                        onPressed: onNext,
                      ),
                    ],
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
