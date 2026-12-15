import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/glass_icon_button.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

/// Round buttons floating above the window.
class EditorTopBar extends StatelessWidget {
  final bool fromLearning;
  final VoidCallback onBack;
  final VoidCallback onTemplates;
  final VoidCallback onExport;
  final VoidCallback onSearch;
  final VoidCallback onSettings;

  /// Takes the middle of the row on screens without height for it elsewhere.
  final Widget? dock;

  const EditorTopBar({
    super.key,
    required this.fromLearning,
    required this.onBack,
    required this.onTemplates,
    required this.onExport,
    required this.onSearch,
    required this.onSettings,
    this.dock,
  });

  @override
  Widget build(BuildContext context) {
    final dock = this.dock;
    return Row(spacing: 8, children: [
      GlassIconButton(
          icon: fromLearning ? AppIcons.arrowLeft : AppIcons.house,
          tooltip: fromLearning ? 'Voltar à aula' : 'Voltar à Home',
          onPressed: onBack),
      GlassIconButton(
          icon: AppIcons.layoutGrid,
          tooltip: 'Modelos',
          onPressed: onTemplates),
      Expanded(
        child: dock == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(heightFactor: 1, child: dock)),
      ),
      GlassIconButton(
          icon: AppIcons.download,
          tooltip: 'Exportar arquivo',
          onPressed: onExport),
      GlassIconButton(
          icon: AppIcons.search, tooltip: 'Buscar', onPressed: onSearch),
      GlassIconButton(
          icon: AppIcons.slidersHorizontal,
          tooltip: 'Configurações',
          onPressed: onSettings),
    ]);
  }
}

/// Rounded window with the open panel.
///
/// The panel fills it from edge to edge and reads, as its [MediaQuery] padding,
/// how much of it the glass on top covers. That is what makes the content
/// scroll behind the [header], the [toolbar] and the dock.
class EditorWindow extends StatelessWidget {
  static const radius = BorderRadius.all(Radius.circular(28));

  /// From the border of the window to the glass floating inside it.
  static const gap = 6.0;

  final Widget child;
  final EditorWindowHeader? header;

  /// Sits at the bottom, over the content.
  final Widget? toolbar;
  final double toolbarHeight;

  /// Height at the bottom of the window hidden by what floats over it.
  final double coveredBottom;

  const EditorWindow({
    super.key,
    required this.child,
    this.header,
    this.toolbar,
    this.toolbarHeight = 0,
    this.coveredBottom = 0,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final header = this.header;
    final toolbar = this.toolbar;
    final covered = EdgeInsets.only(
      top: header == null ? 0 : gap + EditorWindowHeader.height,
      bottom: toolbar == null ? coveredBottom : gap + toolbarHeight,
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
          borderRadius: radius, border: Border.all(color: t.line)),
      child: Stack(children: [
        // First and always in this place, so that the bars around it can come
        // and go without dropping the text field and its keyboard.
        Positioned.fill(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(padding: covered),
            child: child,
          ),
        ),
        Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: covered.top,
            child: const ScrollEdge(Alignment.topCenter)),
        Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: covered.bottom,
            child: const ScrollEdge(Alignment.bottomCenter)),
        if (header != null)
          Positioned(top: gap, left: gap, right: gap, child: header),
        if (toolbar != null)
          Positioned(bottom: gap, left: gap, right: gap, child: toolbar),
      ]),
    );
  }
}

/// Dissolves the content on its way under the glass, so that no loose bits of it
/// show between the glass and the border of the window.
class ScrollEdge extends StatelessWidget {
  final Alignment edge;

  /// Part of the height, from [edge], where nothing shows.
  final double solid;

  const ScrollEdge(this.edge, {super.key, this.solid = .2});

  @override
  Widget build(BuildContext context) {
    final surface = context.tokens.surface;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: edge,
            end: -edge,
            colors: [surface, surface, surface.withValues(alpha: 0)],
            stops: [0, solid, 1],
          ),
        ),
      ),
    );
  }
}

/// Glass title bar of the window: the three dots, the file and its state.
class EditorWindowHeader extends StatelessWidget {
  static const double height = 42;

  final String fileName;

  /// Null when the panel is not a file that the user edits.
  final bool? saved;

  const EditorWindowHeader({super.key, required this.fileName, this.saved});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LiquidGlass(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                      color: t.lineStrong.withValues(alpha: .55),
                      shape: BoxShape.circle),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.codeSmall.copyWith(color: t.ink)),
              ),
              if (saved case final saved?) ...[
                const SizedBox(width: 12),
                Icon(saved ? AppIcons.check : AppIcons.triangleAlert,
                    size: 14, color: saved ? t.inkMuted : t.danger),
                const SizedBox(width: 5),
                Text(saved ? 'Salvo' : 'Não salvo',
                    style: AppText.caption
                        .copyWith(color: saved ? t.inkMuted : t.danger)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
