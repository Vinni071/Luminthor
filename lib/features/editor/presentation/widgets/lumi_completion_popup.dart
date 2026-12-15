import 'package:flutter/material.dart';

import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/lumi_completion.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

class LumiCompletionPopup extends StatefulWidget {
  /// Tall enough to be a comfortable touch target.
  static const itemExtent = 40.0;

  final List<LumiCompletion> items;
  final int selectedIndex;
  final ValueChanged<LumiCompletion> onSelected;

  const LumiCompletionPopup({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  State<LumiCompletionPopup> createState() => _LumiCompletionPopupState();
}

class _LumiCompletionPopupState extends State<LumiCompletionPopup> {
  final _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant LumiCompletionPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _revealSelected() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final top = widget.selectedIndex * LumiCompletionPopup.itemExtent;
    final bottom = top + LumiCompletionPopup.itemExtent;
    if (top < position.pixels) {
      _scrollController.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      _scrollController.jumpTo(bottom - position.viewportDimension);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Keep taps inside the editor's input region so the keyboard, the focus and
    // the cursor stay active when a suggestion is chosen.
    return TextFieldTapRegion(
      child: ExcludeFocus(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: LiquidGlass(
            borderRadius: BorderRadius.circular(AppRadius.md),
            lens: GlassLens.panel,
            fill: t.glassPanel,
            child: Material(
              type: MaterialType.transparency,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                itemExtent: LumiCompletionPopup.itemExtent,
                itemCount: widget.items.length,
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  return InkWell(
                    key: ValueKey('lumi-completion-${item.label}'),
                    onTap: () => widget.onSelected(item),
                    child: Container(
                      decoration: BoxDecoration(
                          color:
                              index == widget.selectedIndex ? t.voltSoft : null,
                          borderRadius: BorderRadius.circular(10)),
                      margin: const EdgeInsets.all(4),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.code.copyWith(
                                  fontSize: 13,
                                  color: t.ink,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              item.detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption
                                  .copyWith(fontSize: 11, color: t.inkMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
