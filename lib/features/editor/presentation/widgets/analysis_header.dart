import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// Margins of the analysis tabs, which scroll behind the glass of the window.
EdgeInsets analysisPadding(BuildContext context) {
  final covered = MediaQuery.paddingOf(context);
  return EdgeInsets.fromLTRB(14, covered.top, 14, covered.bottom + 14);
}

/// Title of a compiler stage and what it did with the code.
class AnalysisHeader extends StatelessWidget {
  final String title;
  final String stage;

  const AnalysisHeader({super.key, required this.title, required this.stage});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(title, style: AppText.heading),
          Text(stage,
              style: AppText.caption.copyWith(color: context.tokens.inkMuted)),
        ],
      ),
    );
  }
}

/// Shown by the analysis tabs while there is nothing to analyse.
class AnalysisPlaceholder extends StatelessWidget {
  final IconData icon;
  final String text;

  /// What to do next, such as the button that starts the debugger.
  final Widget? action;

  const AnalysisPlaceholder(
      {super.key, required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Center(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.all(AppSpace.s5) + MediaQuery.paddingOf(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(children: [
            IconTile(icon, size: 56, highlighted: action != null),
            const SizedBox(height: AppSpace.s4),
            Text(text,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: context.tokens.inkMuted)),
            if (action != null) ...[
              const SizedBox(height: AppSpace.s5),
              action,
            ],
          ]),
        ),
      ),
    );
  }
}
