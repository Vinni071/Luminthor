import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/lumi_code_view.dart';

/// Shows the whole program; completes with true when the learner wants it.
Future<bool> showTemplatePreview(
    BuildContext context, CodeTemplate template) async {
  final use = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _TemplatePreview(template: template),
  );
  return use ?? false;
}

class _TemplatePreview extends StatelessWidget {
  final CodeTemplate template;

  const _TemplatePreview({required this.template});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(template.title, style: AppText.title),
                        const SizedBox(height: 4),
                        Text(template.description,
                            style: AppText.body.copyWith(color: t.inkMuted)),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          AppBadge(template.category, tone: BadgeTone.volt),
                          AppBadge('${template.lineCount} linhas'),
                        ]),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: t.surface2,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md)),
                          child: LumiCodeView(template.code,
                              fontSize: 13, showLineNumbers: true),
                        ),
                      ]),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                  key: const ValueKey('use-template'),
                  label: 'Usar template',
                  icon: AppIcons.plus,
                  onPressed: () => Navigator.pop(context, true)),
            ]),
      ),
    );
  }
}
