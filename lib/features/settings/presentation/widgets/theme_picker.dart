import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';

/// Theme choice drawn as three small screens.
class ThemePicker extends StatelessWidget {
  static const _options = [
    (mode: ThemeMode.dark, label: 'Escuro', tokens: [AppTokens.dark]),
    (mode: ThemeMode.light, label: 'Claro', tokens: [AppTokens.light]),
    (
      mode: ThemeMode.system,
      label: 'Sistema',
      tokens: [AppTokens.dark, AppTokens.light]
    ),
  ];

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  const ThemePicker({super.key, required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(children: [
      for (final option in _options) ...[
        if (option != _options.first) const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            key: ValueKey('settings-theme-${option.mode.name}'),
            inMutuallyExclusiveGroup: true,
            checked: option.mode == mode,
            label: 'Tema ${option.label}',
            excludeSemantics: true,
            onTap: () => onChanged(option.mode),
            child: InkWell(
              onTap: () => onChanged(option.mode),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Column(children: [
                _MiniScreen(
                    tokens: option.tokens, selected: option.mode == mode),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(children: [
                    _RadioDot(selected: option.mode == mode),
                    const SizedBox(width: 6),
                    Text(option.label,
                        style: AppText.label.copyWith(
                            fontSize: 13,
                            color: option.mode == mode ? t.ink : t.inkMuted)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ],
    ]);
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;

  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: selected ? t.volt : t.lineStrong, width: selected ? 5 : 2),
      ),
    );
  }
}

/// A screen in miniature, split in halves when it has two themes.
class _MiniScreen extends StatelessWidget {
  final List<AppTokens> tokens;
  final bool selected;

  const _MiniScreen({required this.tokens, required this.selected});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: 92,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? t.volt : t.line, width: 2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final theme in tokens)
          Expanded(
            child: Container(
              color: theme.bg,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(theme.volt, .45),
                    const SizedBox(height: 5),
                    _bar(theme.surface3, .75),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: theme.line),
                        ),
                      ),
                    ),
                  ]),
            ),
          ),
      ]),
    );
  }

  Widget _bar(Color color, double width) => FractionallySizedBox(
        widthFactor: width,
        child: Container(
          height: 6,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(3)),
        ),
      );
}
