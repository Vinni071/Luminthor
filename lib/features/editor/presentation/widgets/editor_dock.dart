import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/liquid_glass_nav_bar.dart';
import 'package:luminthor/shared/widgets/press_surface.dart';

/// Editor panels, in the order of the dock.
enum EditorPanel {
  code('Editor', AppIcons.codeXml),
  tokens('Tokens', AppIcons.braces, 'tokens.json'),
  ast('AST', AppIcons.listTree, 'ast.tree'),
  trace('Trace', AppIcons.activity, 'trace.log');

  final String label;
  final IconData icon;

  /// Title of the window. The code shows the name of the open file instead.
  final String? fileName;

  const EditorPanel(this.label, this.icon, [this.fileName]);
}

/// Glass bar that switches between the panels and runs the code.
class EditorDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isLoading;
  final VoidCallback onExecute;

  const EditorDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.isLoading,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: LayoutBuilder(
        builder: (context, constraints) => LiquidGlassNavBar(
          key: const ValueKey('editor-dock'),
          selectedIndex: selectedIndex,
          onSelected: onSelected,
          items: [
            for (final panel in EditorPanel.values)
              LiquidGlassNavItem(
                  key: ValueKey('editor-dock-${panel.name}'),
                  icon: panel.icon,
                  label: panel.label),
          ],
          actionWidth: constraints.maxWidth < 320 ? 72 : 84,
          action: ExecuteButton(
              key: const ValueKey('editor-execute'),
              busy: isLoading,
              onPressed: onExecute),
        ),
      ),
    );
  }
}

/// Runs the code. Its icon and label line up with the tabs of the dock.
class ExecuteButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onPressed;

  const ExecuteButton({super.key, required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PressSurface(
      onTap: busy ? null : onPressed,
      color: t.volt,
      stepColor: t.voltPress,
      shape: const StadiumBorder(),
      child: Column(children: [
        const SizedBox(height: 7),
        SizedBox(
          height: 30,
          child: Center(
            child: busy
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: t.onVolt),
                  )
                : Icon(AppIcons.playFilled, size: 20, color: t.onVolt),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 16,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              // Clear of the round ends of the button.
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('Executar',
                  maxLines: 1,
                  style: AppText.caption.copyWith(
                      color: t.onVolt,
                      fontSize: 11,
                      height: 14 / 11,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ]),
    );
  }
}
