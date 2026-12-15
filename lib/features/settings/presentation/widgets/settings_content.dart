import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/settings/domain/entities/app_settings.dart';
import 'package:luminthor/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:luminthor/features/settings/presentation/widgets/theme_picker.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/lumi_code_view.dart';

/// Every preference of the app. Shown both in the Home's last tab and in the
/// page opened from the editor.
class SettingsContent extends ConsumerWidget {
  static const _preview = 'if nota >= 7 {\n  print("Aprovado");\n}';

  const SettingsContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final size = '${settings.fontSize.toInt()} px';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const GroupLabel('Aparência'),
      AppCard(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const _RowTitle(icon: AppIcons.moon, title: 'Tema'),
          const SizedBox(height: AppSpace.s3),
          ThemePicker(
              mode: settings.themeMode, onChanged: notifier.setThemeMode),
        ]),
      ),
      const SizedBox(height: AppSpace.s5),
      const GroupLabel('Editor'),
      AppCard(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _RowTitle(
              icon: AppIcons.type,
              title: 'Tamanho da fonte',
              trailing: AppBadge(size, tone: BadgeTone.volt)),
          const SizedBox(height: AppSpace.s2),
          Row(children: [
            ExcludeSemantics(
                child: Text('A',
                    style: AppText.caption.copyWith(color: t.inkMuted))),
            Expanded(
              child: Slider(
                key: const ValueKey('settings-font-size'),
                value: settings.fontSize,
                min: AppSettings.minFontSize,
                max: AppSettings.maxFontSize,
                divisions:
                    (AppSettings.maxFontSize - AppSettings.minFontSize).toInt(),
                label: size,
                semanticFormatterCallback: (value) =>
                    'Fonte do editor: ${value.toInt()} pixels',
                onChanged: notifier.setFontSize,
              ),
            ),
            const ExcludeSemantics(child: Text('A', style: AppText.title)),
          ]),
          const SizedBox(height: AppSpace.s2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
                color: t.surface2,
                borderRadius: BorderRadius.circular(AppRadius.md)),
            child: LumiCodeView(_preview, fontSize: settings.fontSize),
          ),
        ]),
      ),
      const SizedBox(height: AppSpace.s5),
      const GroupLabel('Engine'),
      const AppCard(
        child: Column(children: [
          _RowTitle(
              icon: AppIcons.cpu,
              title: 'Lumi Engine',
              subtitle: 'O compilador que roda no seu aparelho'),
          SizedBox(height: AppSpace.s2),
          _Fact(label: 'Versão', value: '0.1.0'),
          _Fact(label: 'Escrita em', value: 'Rust'),
          _Fact(label: 'Funcionamento', value: 'sem internet'),
        ]),
      ),
      const SizedBox(height: AppSpace.s5),
      const GroupLabel('Sobre'),
      AppCard(
        child: Text(
            'O Luminthor é um ambiente para aprender lógica de programação e ver, por dentro, como um compilador entende o seu código.',
            style: AppText.body.copyWith(color: t.inkMuted)),
      ),
    ]);
  }
}

class _RowTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _RowTitle({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    return Row(children: [
      IconTile(icon, size: 36),
      const SizedBox(width: AppSpace.s3),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: AppText.body.copyWith(fontWeight: FontWeight.w500)),
          if (subtitle != null)
            Text(subtitle,
                style:
                    AppText.caption.copyWith(color: context.tokens.inkMuted)),
        ]),
      ),
      if (trailing != null) ...[const SizedBox(width: 8), trailing],
    ]);
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(children: [
        Expanded(
          child: Text(label,
              style: AppText.label.copyWith(
                  color: context.tokens.inkMuted, fontWeight: FontWeight.w500)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Text(value, textAlign: TextAlign.right, style: AppText.codeSmall),
        ),
      ]),
    );
  }
}
