import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/core/branding/luminthor_logo.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/shared/widgets/liquid_glass_nav_bar.dart';

const _destinations = {
  HomeSection.home: (icon: AppIcons.house, label: 'Início'),
  HomeSection.files: (icon: AppIcons.folder, label: 'Arquivos'),
  HomeSection.templates: (icon: AppIcons.layoutGrid, label: 'Templates'),
  HomeSection.learning: (icon: AppIcons.route, label: 'Aprender'),
  HomeSection.settings: (icon: AppIcons.slidersHorizontal, label: 'Ajustes'),
};

/// Symbol and name side by side.
class LuminthorBrand extends StatelessWidget {
  const LuminthorBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.tokens.isDark;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ExcludeSemantics(
          child:
              LuminthorLogo(isDark: isDark, width: 30, part: LogoPart.symbol)),
      const SizedBox(width: 10),
      LuminthorLogo(isDark: isDark, width: 112, part: LogoPart.wordmark),
    ]);
  }
}

/// Floating glass bar used below the desktop breakpoint.
class HomeBottomBar extends StatelessWidget {
  final HomeSection selected;
  final ValueChanged<HomeSection> onSelect;

  const HomeBottomBar(
      {super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          12 + insets.left, 0, 12 + insets.right, math.max(14, insets.bottom)),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: LiquidGlassNavBar(
            key: const ValueKey('home-nav'),
            selectedIndex: selected.index,
            onSelected: (index) => onSelect(HomeSection.values[index]),
            items: [
              for (final section in HomeSection.values)
                LiquidGlassNavItem(
                  key: ValueKey('home-nav-${section.index}'),
                  icon: _destinations[section]!.icon,
                  label: _destinations[section]!.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Desktop navigation with branding, the same destinations and the guide.
class HomeSidebar extends StatelessWidget {
  final HomeSection selected;
  final ValueChanged<HomeSection> onSelect;
  final VoidCallback onShowGuide;

  const HomeSidebar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onShowGuide,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: 232,
      decoration: BoxDecoration(
          color: t.surface, border: Border(right: BorderSide(color: t.line))),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // Keeps the guide at the bottom, but lets short windows scroll.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: SafeArea(
                right: false,
                minimum: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: LuminthorBrand()),
                      ),
                      const SizedBox(height: 32),
                      for (final section in HomeSection.values)
                        _SidebarItem(
                          icon: _destinations[section]!.icon,
                          label: _destinations[section]!.label,
                          selected: section == selected,
                          onTap: () => onSelect(section),
                        ),
                      const Spacer(),
                      const SizedBox(height: 24),
                      TextButton.icon(
                        onPressed: onShowGuide,
                        style: TextButton.styleFrom(
                            foregroundColor: t.inkMuted,
                            alignment: Alignment.centerLeft),
                        // Same columns as the destinations above.
                        icon: const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(AppIcons.info, size: 20),
                        ),
                        label: const Text('Como funciona'),
                      ),
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? t.voltSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(children: [
                Icon(icon, size: 20, color: selected ? t.voltText : t.inkMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label.copyWith(
                          color: t.ink,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
