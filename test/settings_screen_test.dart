import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/app/app.dart';
import 'package:luminthor/app/router/app_router.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/features/settings/presentation/viewmodels/settings_view_model.dart';

void main() {
  Future<ProviderContainer> pumpSettings(WidgetTester tester,
      {Size size = const Size(390, 844), double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    AppRouter.router.go('/settings');
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MyApp(showSplash: false),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  for (final size in const [Size(1440, 900), Size(390, 844), Size(320, 568)]) {
    testWidgets('Settings fit ${size.width.toInt()}px in both themes',
        (tester) async {
      final container = await pumpSettings(tester, size: size);
      expect(tester.takeException(), isNull);
      container.read(settingsProvider.notifier).setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Settings stay usable with enlarged text', (tester) async {
    await pumpSettings(tester, size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('The theme picker applies each choice', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container = await pumpSettings(tester);
    AppTokens tokens() =>
        tester.element(find.byKey(const ValueKey('settings-font-size'))).tokens;

    for (final (mode, expected) in [
      (ThemeMode.light, AppTokens.light),
      (ThemeMode.dark, AppTokens.dark),
      (ThemeMode.system, AppTokens.light),
    ]) {
      await tester.tap(find.byKey(ValueKey('settings-theme-${mode.name}')));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).themeMode, mode);
      expect(tokens().bg, expected.bg);
    }
  });

  testWidgets('The slider changes the editor font', (tester) async {
    final container = await pumpSettings(tester);
    final initialSize = container.read(settingsProvider).fontSize;
    await tester.tapAt(tester
        .getRect(find.byKey(const ValueKey('settings-font-size')))
        .centerRight
        .translate(-60, 0));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).fontSize, isNot(initialSize));
    expect(find.text('${container.read(settingsProvider).fontSize.toInt()} px'),
        findsWidgets);
  });

  testWidgets('Back returns to Home', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('O que vamos programar hoje?'), findsOneWidget);
  });
}
