import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/features/home/presentation/widgets/file_list.dart';
import 'package:luminthor/features/home/presentation/widgets/home_search_field.dart';
import 'package:luminthor/features/home/presentation/widgets/home_section_view.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// Every file of the workspace, grouped by when it was last edited.
class FilesSection extends StatelessWidget {
  final HomeFilter filter;
  final List<WorkspaceDocument> documents;
  final bool opening;
  final ValueChanged<String> onSearch;
  final ValueChanged<WorkspaceDocument> onOpen;
  final VoidCallback onImportFile;

  const FilesSection({
    super.key,
    required this.filter,
    required this.documents,
    required this.opening,
    required this.onSearch,
    required this.onOpen,
    required this.onImportFile,
  });

  @override
  Widget build(BuildContext context) {
    final groups = filter.groupedDocuments(documents);
    return HomeSectionView(
      key: const ValueKey('home-section-1'),
      bottomSpace: 76,
      children: [
        ScreenTitle('Arquivos', actions: [
          AppTileButton(
              icon: opening ? AppIcons.hourglass : AppIcons.upload,
              tooltip: 'Abrir arquivo do dispositivo',
              onPressed: opening ? null : onImportFile),
        ]),
        const SizedBox(height: AppSpace.s1),
        HomeSearchField(hint: 'Buscar arquivos .lumi', onChanged: onSearch),
        const SizedBox(height: AppSpace.s5),
        if (groups.isEmpty) NoFilesCard(searching: filter.query.isNotEmpty),
        for (final MapEntry(key: recency, value: files) in groups.entries) ...[
          GroupLabel(recency.label),
          FileList(documents: files, onOpen: onOpen),
          const SizedBox(height: AppSpace.s5),
        ],
      ],
    );
  }
}
