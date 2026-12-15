import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/source_search.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// Bottom sheet listing the starter templates.
class TemplatePickerSheet extends StatelessWidget {
  final ValueChanged<CodeTemplate> onSelected;

  const TemplatePickerSheet({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: EditorTemplates.templates.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final template = EditorTemplates.templates[index];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(template.title, style: AppText.label),
            subtitle: Text(template.description,
                style: AppText.caption.copyWith(color: t.inkMuted)),
            trailing: const RowChevron(),
            onTap: () => onSelected(template),
          );
        },
      ),
    );
  }
}

/// Bottom sheet that counts occurrences of a text in [source].
class SourceSearchSheet extends StatefulWidget {
  final String source;

  const SourceSearchSheet({super.key, required this.source});

  @override
  State<SourceSearchSheet> createState() => _SourceSearchSheetState();
}

class _SourceSearchSheetState extends State<SourceSearchSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final query = _controller.text.trim();
    final matches = countOccurrences(widget.source, query);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar no arquivo',
                prefixIcon: Icon(AppIcons.search, size: 20, color: t.inkMuted),
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            Semantics(
              liveRegion: true,
              child: Text(
                  query.isEmpty
                      ? 'Digite para procurar.'
                      : switch (matches) {
                          0 => 'Nenhuma ocorrência encontrada.',
                          1 => '1 ocorrência encontrada.',
                          _ => '$matches ocorrências encontradas.',
                        },
                  style: AppText.caption.copyWith(color: t.inkMuted)),
            ),
          ],
        ),
      ),
    );
  }
}
