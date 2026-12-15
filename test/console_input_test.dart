import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/app/theme/app_theme.dart';
import 'package:luminthor/features/editor/presentation/screens/editor_screen.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/console_panel.dart';
import 'package:luminthor/src/rust/api.dart';

/// Mimics the engine for `print(read("a: ") * read("b: "))`.
CompileResult multiply(List<String> input) {
  final prompts = ['a: ', 'b: '];
  final output = StringBuffer();
  for (var i = 0; i < prompts.length; i++) {
    output.write(prompts[i]);
    if (i >= input.length) {
      return CompileResult(
        tokens: const [],
        output: output.toString(),
        errors: const [],
        memoryState: const {},
        executionTrace: const [],
        warnings: const [],
        success: false,
        awaitingInput: true,
      );
    }
    output.writeln(input[i]);
  }
  output.writeln(int.parse(input[0]) * int.parse(input[1]));
  return CompileResult(
    tokens: const [],
    output: output.toString(),
    errors: const [],
    memoryState: const {},
    executionTrace: const [],
    warnings: const [],
    success: true,
    awaitingInput: false,
  );
}

void main() {
  test('Each submitted line replays the program with every line so far',
      () async {
    final calls = <List<String>>[];
    final container = ProviderContainer(overrides: [
      sourceCompilerProvider.overrideWithValue((source, input) async {
        calls.add(input);
        return multiply(input);
      }),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(editorProvider.notifier);
    notifier.updateSource('print(read("a: ") * read("b: "))');

    await notifier.runCompilation();
    expect(container.read(editorProvider).isAwaitingInput, isTrue);
    expect(container.read(editorProvider).visibleOutput, 'a: ');

    await notifier.submitInput('6');
    expect(container.read(editorProvider).visibleOutput, 'a: 6\nb: ');

    await notifier.submitInput('7');
    final state = container.read(editorProvider);
    expect(state.isAwaitingInput, isFalse);
    expect(state.compileResult?.success, isTrue);
    expect(state.visibleOutput, 'a: 6\nb: 7\n42\n');
    expect(calls, [
      <String>[],
      ['6'],
      ['6', '7'],
    ]);

    // Running again starts over without the lines typed before.
    await notifier.runCompilation();
    expect(calls.last, isEmpty);
    expect(container.read(editorProvider).input, isEmpty);

    // Without a pending read, there is nothing to submit to.
    await notifier.submitInput('6');
    await notifier.submitInput('7');
    expect(calls, hasLength(6));
    await notifier.submitInput('extra');
    expect(calls, hasLength(6));
  });

  test('Editing the code discards a run that is waiting for input', () async {
    final pending = Completer<CompileResult>();
    final container = ProviderContainer(overrides: [
      sourceCompilerProvider.overrideWithValue(
        (source, input) =>
            input.isEmpty ? Future.value(multiply(input)) : pending.future,
      ),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(editorProvider.notifier);
    notifier.updateSource('print(read("a: ") * read("b: "))');
    await notifier.runCompilation();

    final run = notifier.submitInput('6');
    notifier.updateSource('print(1)');
    pending.complete(multiply(['6']));
    await run;

    final state = container.read(editorProvider);
    expect(state.source, 'print(1)');
    expect(state.compileResult, isNull);
    expect(state.input, isEmpty);
    expect(state.isAwaitingInput, isFalse);
  });

  testWidgets('The console asks for input below the prompt and sends it',
      (tester) async {
    final container = ProviderContainer(overrides: [
      sourceCompilerProvider
          .overrideWithValue((source, input) async => multiply(input)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(body: ConsolePanel()),
      ),
    ));
    final notifier = container.read(editorProvider.notifier);
    notifier.updateSource('print(read("a: ") * read("b: "))');
    final field = find.byKey(const ValueKey('console-input'));
    expect(field, findsNothing);

    await notifier.runCompilation();
    await tester.pumpAndSettle();
    expect(find.text('a: '), findsOneWidget);
    expect(field, findsOneWidget);

    await tester.enterText(field, '6');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('a: 6\nb: '), findsOneWidget);

    await tester.enterText(field, '7');
    await tester.tap(find.byTooltip('Enviar entrada'));
    await tester.pumpAndSettle();
    expect(find.text('a: 6\nb: 7\n42\n'), findsOneWidget);
    expect(field, findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (size, keyboard) in const [
    (Size(390, 844), 320.0),
    (Size(320, 568), 280.0),
    (Size(640, 320), 230.0),
  ]) {
    testWidgets('The input stays above the keyboard at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: [
        sourceCompilerProvider
            .overrideWithValue((source, input) async => multiply(input)),
      ]);
      addTearDown(container.dispose);
      container
          .read(editorProvider.notifier)
          .updateSource('print(read("a: ") * read("b: "))');
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child:
            MaterialApp(theme: AppTheme.darkTheme, home: const EditorScreen()),
      ));
      await tester.tap(find.byKey(const ValueKey('editor-execute')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      final field = find.byKey(const ValueKey('console-input'));
      expect(field, findsOneWidget);
      expect(tester.getRect(field).bottom,
          lessThanOrEqualTo(size.height - keyboard));
      await tester.enterText(field, '6');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(find.text('a: 6\nb: '), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
