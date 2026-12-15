import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_theme.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/features/editor/presentation/screens/editor_screen.dart';
import 'package:luminthor/features/learning/domain/entities/learning_path.dart';
import 'package:luminthor/features/learning/domain/entities/learning_progress.dart';
import 'package:luminthor/features/learning/presentation/widgets/lesson_path.dart';
import 'package:luminthor/shared/widgets/liquid_glass_nav_bar.dart';

/// Distance between the middle of what [icon] draws and the middle of its box,
/// for an icon 100px wide.
Future<Offset> _inkOffset(IconData icon) async {
  const size = 100;
  final recorder = ui.PictureRecorder();
  TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
          fontFamily: icon.fontFamily,
          fontSize: size.toDouble(),
          // As the Icon widget does.
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
          color: Colors.white),
    ),
  )
    ..layout()
    ..paint(Canvas(recorder), Offset.zero);
  final image = await recorder.endRecording().toImage(size, size);
  final pixels = (await image.toByteData())!;
  var ink = Rect.zero;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (pixels.getUint8((y * size + x) * 4 + 3) < 128) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      ink = ink.isEmpty ? pixel : ink.expandToInclude(pixel);
    }
  }
  return ink.center - const Offset(size / 2, size / 2);
}

void main() {
  testWidgets('Icons are drawn in the middle of their box', (tester) async {
    await tester.runAsync(() async {
      final bytes = File('assets/fonts/LuminthorIcons.ttf').readAsBytesSync();
      await (FontLoader('LuminthorIcons')
            ..addFont(Future.value(ByteData.sublistView(bytes))))
          .load();
      for (final (name, icon) in const [
        ('plus', AppIcons.plus),
        ('house', AppIcons.house),
        ('folder', AppIcons.folder),
        ('check', AppIcons.check),
        ('chevronLeft', AppIcons.chevronLeft),
        ('chevronRight', AppIcons.chevronRight),
        ('ellipsisVertical', AppIcons.ellipsisVertical),
        ('fileCode2', AppIcons.fileCode2),
        ('lock', AppIcons.lock),
        ('zapFilled', AppIcons.zapFilled),
      ]) {
        final offset = await _inkOffset(icon);
        expect(offset.dx, closeTo(0, 1), reason: '$name, sideways');
        expect(offset.dy, closeTo(0, 1), reason: '$name, up and down');
      }
    });
  });

  testWidgets('The resting pill surrounds the icon of its tab', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.darkTheme,
      home: Align(
        alignment: Alignment.bottomCenter,
        child: LiquidGlassNavBar(
          selectedIndex: 1,
          onSelected: (_) {},
          items: const [
            LiquidGlassNavItem(icon: AppIcons.house, label: 'Início'),
            LiquidGlassNavItem(icon: AppIcons.folder, label: 'Arquivos'),
          ],
        ),
      ),
    ));
    final pill = find.byWidgetPredicate((widget) =>
        widget is DecoratedBox &&
        widget.decoration is ShapeDecoration &&
        (widget.decoration as ShapeDecoration).color == AppTokens.dark.volt);
    expect(
        tester.getCenter(pill),
        within(
            distance: .1,
            from: tester.getCenter(find.byIcon(AppIcons.folder))));
  });

  testWidgets('Executar lines up with the tabs beside it', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(theme: AppTheme.darkTheme, home: const EditorScreen()),
    ));
    final dock = find.byKey(const ValueKey('editor-dock'));
    Offset center(Finder finder) =>
        tester.getCenter(find.descendant(of: dock, matching: finder));
    expect(center(find.byIcon(AppIcons.playFilled)).dy,
        center(find.byIcon(AppIcons.braces)).dy);
    expect(center(find.text('Executar')).dy,
        closeTo(center(find.text('Tokens')).dy, 1));
    expect(
        center(find.text('Executar')).dx,
        closeTo(
            tester.getCenter(find.byKey(const ValueKey('editor-execute'))).dx,
            .1));
  });

  testWidgets('The ring of the current lesson surrounds the whole button',
      (tester) async {
    // A lesson and a project, whose button has another shape.
    for (final completed in [0, 2]) {
      final lesson = LearningPath.lessons[completed];
      expect(lesson.isProject, completed == 2);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: LessonNode(
            lesson: lesson,
            progress: LearningProgress(
                LearningPath.lessons.take(completed).map((l) => l.id)),
            leftSide: true,
            onTap: () {},
          ),
        ),
      ));
      final ring =
          tester.getRect(find.byKey(const ValueKey('current-lesson-ring')));
      // The step of the button is part of its height.
      final button =
          tester.getRect(find.byKey(const ValueKey('continue-learning')));
      expect(ring, button.inflate(12));
    }
  });
}
