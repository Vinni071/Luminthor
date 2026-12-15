import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/features/editor/domain/lumi_completion.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_controller.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_completion_popup.dart';

/// Keeps source line numbers and the debug highlight aligned with wrapped text.
class LumiCodeEditor extends StatefulWidget {
  final LumiCodeController controller;
  final FocusNode focusNode;
  final TextStyle style;
  final ValueChanged<String> onChanged;
  final bool readOnly;

  /// Line of the current debugging step.
  final int? highlightedLine;

  /// Lines with a compilation error, whose numbers turn red.
  final Set<int> errorLines;

  /// How far the code goes on being drawn past the edges of the editor, behind
  /// the glass that covers them.
  final EdgeInsets bleed;

  const LumiCodeEditor({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.onChanged,
    this.readOnly = false,
    this.highlightedLine,
    this.errorLines = const {},
    this.bleed = EdgeInsets.zero,
  });

  @override
  State<LumiCodeEditor> createState() => _LumiCodeEditorState();
}

class _LumiCodeEditorState extends State<LumiCodeEditor> {
  /// Space after the text; the line highlight runs under it to the edge.
  static const _endPadding = 12.0;

  final _scrollController = ScrollController();
  bool _needsReveal = true;
  Size? _viewport;

  LumiCompletionResult _completions = LumiCompletionResult.none;
  int _selectedCompletion = 0;
  // Whether the keyboard drives the popup: false when it is scrolled out of
  // view or there is no room to draw it.
  bool _popupVisible = false;
  bool _acceptingCompletion = false;
  late TextEditingValue _lastValue;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.controller.value;
    widget.controller.addListener(_onControllerChanged);
    widget.focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant LumiCodeEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlightedLine != widget.highlightedLine ||
        oldWidget.style != widget.style) {
      _needsReveal = true;
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _lastValue = widget.controller.value;
      _completions = LumiCompletionResult.none;
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChanged);
      widget.focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final previous = _lastValue;
    final current = widget.controller.value;
    _lastValue = current;

    if (current.text == previous.text) {
      // Moving the cursor abandons the word being completed.
      if (current.selection != previous.selection) _closeCompletions();
      return;
    }
    // Deleting only refines a list that is already open.
    final canSuggest =
        current.text.length > previous.text.length || !_completions.isEmpty;
    if (!canSuggest ||
        _acceptingCompletion ||
        widget.readOnly ||
        !widget.focusNode.hasFocus ||
        !current.selection.isCollapsed) {
      _closeCompletions();
      return;
    }
    setState(() {
      _completions =
          lumiCompletionsAt(current.text, current.selection.baseOffset);
      _selectedCompletion = 0;
    });
  }

  void _onFocusChanged() {
    if (!widget.focusNode.hasFocus) _closeCompletions();
  }

  void _closeCompletions() {
    if (_completions.isEmpty) return;
    setState(() => _completions = LumiCompletionResult.none);
  }

  void _acceptCompletion(LumiCompletion item) {
    _acceptingCompletion = true;
    widget.controller.replaceBeforeCursor(_completions.start, item.text,
        suffix: item.suffix);
    _acceptingCompletion = false;
    widget.onChanged(widget.controller.text);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (!_popupVisible || event is KeyUpEvent) return KeyEventResult.ignored;
    final count = _completions.items.length;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() => _selectedCompletion = (_selectedCompletion + 1) % count);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      setState(() =>
          _selectedCompletion = (_selectedCompletion - 1 + count) % count);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.tab) {
      _acceptCompletion(_completions.items[_selectedCompletion]);
    } else if (key == LogicalKeyboardKey.escape) {
      _closeCompletions();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Anchors the popup under the caret, or above it when there is more room.
  Widget? _buildCompletionPopup({
    required Offset caret,
    required double rowHeight,
    required double gutterWidth,
    required BoxConstraints constraints,
  }) {
    const gap = 2.0;
    const maxVisibleItems = 5;
    const maxWidth = 260.0;

    final caretTop = caret.dy;
    final caretBottom = caretTop + rowHeight;
    if (caretBottom <= 0 || caretTop >= constraints.maxHeight) return null;

    final below = constraints.maxHeight - caretBottom - gap;
    final above = caretTop - gap;
    final wanted = LumiCompletionPopup.itemExtent *
        math.min(_completions.items.length, maxVisibleItems);
    final placeBelow = below >= wanted || below >= above;
    final height = math.min(wanted, placeBelow ? below : above);
    if (height < LumiCompletionPopup.itemExtent / 2) return null;

    final width = math.min(maxWidth, constraints.maxWidth);
    final left = (gutterWidth + caret.dx)
        .clamp(0.0, constraints.maxWidth - width)
        .toDouble();
    return Positioned(
      key: const ValueKey('lumi-completion-popup'),
      left: left,
      top: placeBelow ? caretBottom + gap : caretTop - gap - height,
      width: width,
      height: height,
      child: LumiCompletionPopup(
        items: _completions.items,
        selectedIndex: _selectedCompletion,
        onSelected: _acceptCompletion,
      ),
    );
  }

  void _revealLine(Rect line, double viewportHeight) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      var target = position.pixels;
      if (line.top < target) {
        target = line.top;
      } else if (line.bottom > target + viewportHeight) {
        target = line.height > viewportHeight
            ? line.top
            : line.bottom - viewportHeight;
      }
      target = target.clamp(0.0, position.maxScrollExtent).toDouble();
      if (target != position.pixels) _scrollController.jumpTo(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final strut =
        StrutStyle.fromTextStyle(widget.style, forceStrutHeight: true);
    final t = context.tokens;
    final bleed = widget.bleed;
    final clip = bleed == EdgeInsets.zero ? Clip.hardEdge : Clip.none;

    return LayoutBuilder(builder: (context, constraints) {
      final viewport = Size(constraints.maxWidth, constraints.maxHeight);
      if (_viewport != viewport) {
        _viewport = viewport;
        _needsReveal = true;
      }
      return AnimatedBuilder(
        animation: Listenable.merge(
            [widget.controller, widget.focusNode, _scrollController]),
        builder: (context, _) {
          final source = widget.controller.text;
          final starts = <int>[0];
          for (var i = 0; i < source.length; i++) {
            if (source.codeUnitAt(i) == 10) starts.add(i + 1);
          }
          final numberPainter = TextPainter(
            text: TextSpan(text: '${starts.length}', style: widget.style),
            textDirection: TextDirection.ltr,
            textScaler: textScaler,
          )..layout();
          final gutterWidth = math.max(numberPainter.width, 18.0) + 28;
          numberPainter.dispose();

          // EditableText reserves 2px for the cursor and a 1px caret gap.
          final textWidth = math.max(
              0.0, constraints.maxWidth - gutterWidth - _endPadding - 3);
          final painter = TextPainter(
            text: widget.controller.buildTextSpan(
              context: context,
              style: widget.style,
              withComposing: true,
            ),
            textDirection: TextDirection.ltr,
            textScaler: textScaler,
            strutStyle: strut,
          )..layout(minWidth: textWidth, maxWidth: textWidth);
          final metrics = painter.computeLineMetrics();
          final rowHeight = metrics.isEmpty
              ? painter.preferredLineHeight
              : metrics.first.height;
          final tops = starts
              .map((offset) => painter
                  .getOffsetForCaret(
                    TextPosition(offset: offset),
                    Rect.zero,
                  )
                  .dy)
              .toList();
          final lines = List<Rect>.generate(starts.length, (index) {
            final bottom =
                index + 1 < tops.length ? tops[index + 1] : painter.height;
            return Rect.fromLTWH(0, tops[index], constraints.maxWidth,
                math.max(rowHeight, bottom - tops[index]));
          });
          final caret = _completions.isEmpty || widget.readOnly
              ? null
              : painter.getOffsetForCaret(
                  TextPosition(offset: widget.controller.selection.baseOffset),
                  Rect.zero,
                );
          painter.dispose();

          final selected = widget.highlightedLine;
          final selectedRect =
              selected != null && selected > 0 && selected <= lines.length
                  ? lines[selected - 1]
                  : null;
          // While typing, the cursor's line stands out instead.
          final cursor = widget.controller.selection;
          final cursorLine = selected == null &&
                  widget.focusNode.hasFocus &&
                  cursor.isValid &&
                  cursor.isCollapsed
              ? starts.lastIndexWhere((start) => start <= cursor.baseOffset) + 1
              : null;
          if (_needsReveal && selectedRect != null) {
            _needsReveal = false;
            _revealLine(selectedRect, constraints.maxHeight);
          }
          final scrollOffset =
              _scrollController.hasClients ? _scrollController.offset : 0.0;
          final completionPopup = caret == null
              ? null
              : _buildCompletionPopup(
                  caret: caret.translate(0, -scrollOffset),
                  rowHeight: rowHeight,
                  gutterWidth: gutterWidth,
                  constraints: constraints,
                );
          _popupVisible = completionPopup != null;

          return ClipRect(
            clipBehavior: clip,
            child: Stack(
              clipBehavior: clip,
              children: [
                if (cursorLine != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: lines[cursorLine - 1].top - scrollOffset,
                    height: lines[cursorLine - 1].height,
                    child: IgnorePointer(child: ColoredBox(color: t.voltSoft)),
                  ),
                if (selectedRect != null)
                  Positioned(
                    key: const ValueKey('debug-line-highlight'),
                    left: 0,
                    right: 0,
                    top: selectedRect.top - scrollOffset,
                    height: selectedRect.height,
                    child: IgnorePointer(
                      child: Semantics(
                        label: 'Linha $selected em depuração',
                        child: Container(
                          decoration: BoxDecoration(
                            color: t.voltSoft,
                            border: Border(
                                left: BorderSide(color: t.volt, width: 3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                // The highlights above come and go; without a key the field
                // would be rebuilt each time and drop the keyboard.
                Positioned.fill(
                  key: const ValueKey('editor-text'),
                  child: Row(
                    children: [
                      SizedBox(width: gutterWidth),
                      Expanded(
                        child: Focus(
                          canRequestFocus: false,
                          skipTraversal: true,
                          onKeyEvent: _onKeyEvent,
                          child: TextField(
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            scrollController: _scrollController,
                            clipBehavior: clip,
                            expands: true,
                            minLines: null,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            cursorColor: t.voltText,
                            textAlignVertical: TextAlignVertical.top,
                            textDirection: TextDirection.ltr,
                            style: widget.style,
                            strutStyle: strut,
                            decoration: InputDecoration(
                              hintText: '// Escreva seu código Lumi aqui…',
                              hintStyle:
                                  widget.style.copyWith(color: t.inkSubtle),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: widget.onChanged,
                            readOnly: widget.readOnly,
                          ),
                        ),
                      ),
                      const SizedBox(width: _endPadding),
                    ],
                  ),
                ),
                for (var i = 0; i < lines.length; i++)
                  if (lines[i].top - scrollOffset <
                          constraints.maxHeight + bleed.bottom &&
                      lines[i].top + rowHeight - scrollOffset > -bleed.top)
                    Positioned(
                      top: lines[i].top - scrollOffset,
                      left: 0,
                      width: gutterWidth - 12,
                      height: rowHeight,
                      child: IgnorePointer(
                        child: Text(
                          '${i + 1}',
                          key: ValueKey('editor-line-${i + 1}'),
                          textAlign: TextAlign.right,
                          style: widget.style.copyWith(
                            color: widget.errorLines.contains(i + 1)
                                ? t.danger
                                : i + 1 == (selected ?? cursorLine)
                                    ? t.voltText
                                    : t.inkSubtle,
                          ),
                          strutStyle: strut,
                        ),
                      ),
                    ),
                if (completionPopup != null) completionPopup,
              ],
            ),
          );
        },
      );
    });
  }
}
