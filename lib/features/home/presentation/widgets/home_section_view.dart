import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';

/// Scrolling page of a tab: content centred in a readable column, clear of the
/// status bar and of the glass bar floating over the bottom.
class HomeSectionView extends StatelessWidget {
  static const _maxWidth = 920.0;

  final List<Widget> children;

  /// Extra room for a button floating over the end of the list.
  final double bottomSpace;

  const HomeSectionView(
      {super.key, required this.children, this.bottomSpace = 0});

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final side =
          math.max(AppSpace.s4, (constraints.maxWidth - _maxWidth) / 2);
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
            side + insets.left,
            insets.top + AppSpace.s2,
            side + insets.right,
            insets.bottom + AppSpace.s5 + bottomSpace),
        children: children,
      );
    });
  }
}
