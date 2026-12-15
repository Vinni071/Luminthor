import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_theme.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';
import 'package:luminthor/shared/widgets/liquid_glass_nav_bar.dart';

const _labels = ['Início', 'Arquivos', 'Templates', 'Aprender', 'Ajustes'];

class _Host extends StatefulWidget {
  final ValueChanged<int> onSelected;

  const _Host({required this.onSelected});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        bottomNavigationBar: LiquidGlassNavBar(
          selectedIndex: _index,
          onSelected: (index) {
            widget.onSelected(index);
            setState(() => _index = index);
          },
          items: [
            for (final label in _labels)
              LiquidGlassNavItem(
                  key: ValueKey(label), icon: AppIcons.house, label: label),
          ],
        ),
      );
}

void main() {
  late List<int> selections;

  Future<void> pumpBar(WidgetTester tester, {bool reduceMotion = false}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    selections = [];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.darkTheme,
      builder: (context, child) => MediaQuery(
          data:
              MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: child!),
      home: _Host(onSelected: selections.add),
    ));
    await tester.pumpAndSettle();
  }

  Offset center(WidgetTester tester, String label) =>
      tester.getCenter(find.byKey(ValueKey(label)));

  testWidgets('A tap selects the tab and the drop comes to rest',
      (tester) async {
    await pumpBar(tester);
    await tester.tapAt(center(tester, 'Aprender'));
    // Would time out if the springs never settled.
    await tester.pumpAndSettle();
    expect(selections, [3]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dragging the drop selects only the tab where it is released',
      (tester) async {
    await pumpBar(tester);
    final gesture = await tester.startGesture(center(tester, 'Início'));
    await tester.pump(const Duration(milliseconds: 200));
    for (final label in ['Arquivos', 'Templates', 'Aprender', 'Templates']) {
      await gesture.moveTo(center(tester, label));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(selections, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selections, [2]);
  });

  testWidgets('Dragging past the edge stays on the last tab', (tester) async {
    await pumpBar(tester);
    final gesture = await tester.startGesture(center(tester, 'Ajustes'));
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.moveBy(const Offset(400, 0));
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selections, [4]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('With reduced motion the tab changes without animating',
      (tester) async {
    await pumpBar(tester, reduceMotion: true);
    await tester.tapAt(center(tester, 'Arquivos'));
    await tester.pump();
    await tester.pump();
    expect(selections, [1]);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Screen readers find five tabs and which one is selected',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester);
    for (final (index, label) in _labels.indexed) {
      expect(
          tester.getSemantics(find.byKey(ValueKey(label))),
          isSemantics(
              label: label,
              isButton: true,
              isSelected: index == 0,
              hasTapAction: true));
    }
    tester.semantics.tap(find.semantics.byLabel('Templates'));
    await tester.pumpAndSettle();
    expect(selections, [2]);
    semantics.dispose();
  });

  testWidgets('The action answers to a slow press without moving the drop',
      (tester) async {
    var pressed = 0;
    final selections = <int>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(
        bottomNavigationBar: LiquidGlassNavBar(
          selectedIndex: 0,
          onSelected: selections.add,
          items: [
            for (final label in _labels.take(4))
              LiquidGlassNavItem(
                  key: ValueKey(label), icon: AppIcons.house, label: label),
          ],
          action: GestureDetector(
            key: const ValueKey('action'),
            behavior: HitTestBehavior.opaque,
            onTap: () => pressed++,
          ),
        ),
      ),
    ));
    final action = find.byKey(const ValueKey('action'));
    final last = tester.getRect(find.byKey(ValueKey(_labels[3])));
    expect(last.right, lessThanOrEqualTo(tester.getRect(action).left));

    // Longer than what lifts the drop from a tab.
    final gesture = await tester.startGesture(tester.getCenter(action));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(pressed, 1);
    expect(selections, isEmpty);
  });

  testWidgets('Glass is painted again when a scroll view carries it',
      (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.darkTheme,
      home: ListView(controller: controller, children: const [
        LiquidGlass(child: SizedBox(height: 60)),
        SizedBox(height: 2000),
      ]),
    ));
    final backdrop = tester.renderObject(find
        .descendant(
            of: find.byType(LiquidGlass),
            matching: find.byWidgetPredicate(
                (widget) => widget.runtimeType.toString() == '_GlassBackdrop'))
        .first);
    expect(backdrop.debugNeedsPaint, isFalse);
    controller.jumpTo(20);
    expect(backdrop.debugNeedsPaint, isTrue);
    await tester.pump();
    expect(backdrop.debugNeedsPaint, isFalse);
  });
}
