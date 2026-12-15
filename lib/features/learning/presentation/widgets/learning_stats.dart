import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/domain/entities/learning_progress.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// Achievements and experience, side by side. Experience is measured in
/// "raios", after the bolt of the brand.
class LearningStats extends StatelessWidget {
  final LearningProgress progress;

  const LearningStats({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final modules = LearningPath.modules.length;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      StatPill(
        key: const ValueKey('achievements'),
        icon: AppIcons.trophy,
        value: '${progress.completedModules}/$modules',
        label: 'Conquistas: ${progress.completedModules} de $modules',
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => _AchievementsDialog(progress: progress),
        ),
      ),
      const SizedBox(width: 8),
      StatPill(
        key: const ValueKey('learning-xp'),
        icon: AppIcons.zapFilled,
        value: '${progress.xp}',
        label: '${progress.xp} raios de experiência',
      ),
    ]);
  }
}

class _AchievementsDialog extends StatelessWidget {
  final LearningProgress progress;

  const _AchievementsDialog({required this.progress});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AlertDialog(
      title: const Text('Suas conquistas'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final module in LearningPath.modules)
              _achievement(
                  t, module, module.lessons.where(progress.isCompleted).length),
          ]),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar')),
      ],
    );
  }

  Widget _achievement(AppTokens t, LumiModule module, int done) {
    final earned = done == module.lessons.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        IconTile(earned ? AppIcons.award : AppIcons.lock, highlighted: earned),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(module.badge, style: AppText.label.copyWith(color: t.ink)),
            Text(
                earned
                    ? 'Conquistada'
                    : '$done de ${module.lessons.length} aulas concluídas',
                style: AppText.caption.copyWith(color: t.inkMuted)),
          ]),
        ),
      ]),
    );
  }
}
