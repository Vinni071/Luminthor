import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/core/utils/relative_date.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// Card with one row per file.
class FileList extends StatelessWidget {
  final List<WorkspaceDocument> documents;
  final ValueChanged<WorkspaceDocument> onOpen;

  const FileList({super.key, required this.documents, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (var i = 0; i < documents.length; i++) ...[
          if (i > 0) const Divider(),
          _FileRow(document: documents[i], onTap: () => onOpen(documents[i])),
        ],
      ]),
    );
  }
}

class _FileRow extends StatelessWidget {
  final WorkspaceDocument document;
  final VoidCallback onTap;

  const _FileRow({required this.document, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final lines = '\n'.allMatches(document.source.trimRight()).length + 1;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            IconTile(AppIcons.fileCode2,
                highlighted: Recency.of(document.updatedAt) == Recency.today),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(document.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label),
                    Text(
                        '${formatRelativeDate(document.updatedAt)} · '
                        '$lines ${lines == 1 ? 'linha' : 'linhas'} · '
                        '${document.origin}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: t.inkMuted)),
                  ]),
            ),
            const SizedBox(width: 8),
            const RowChevron(),
          ]),
        ),
      ),
    );
  }
}

/// Explains why a list has no files and what to do next.
class NoFilesCard extends StatelessWidget {
  final bool searching;

  const NoFilesCard({super.key, this.searching = false});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(children: [
        IconTile(searching ? AppIcons.search : AppIcons.fileCode2),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                searching
                    ? 'Nenhum arquivo encontrado'
                    : 'Sua próxima criação aparece aqui',
                style: AppText.label),
            const SizedBox(height: 2),
            Text(
                searching
                    ? 'Experimente buscar por outro nome.'
                    : 'Crie ou abra um arquivo. Seus códigos ficam salvos neste dispositivo.',
                style:
                    AppText.caption.copyWith(color: context.tokens.inkMuted)),
          ]),
        ),
      ]),
    );
  }
}
