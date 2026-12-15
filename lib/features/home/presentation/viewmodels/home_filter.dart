import 'package:flutter/foundation.dart';
import 'package:luminthor/core/utils/relative_date.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';

/// Home destinations, in navigation order.
enum HomeSection { home, files, templates, learning, settings }

/// What the Home shows for the selected section, search and category.
///
/// This is page-local UI state: `/` and `/learn` are separate pages, so it is
/// held by the screen rather than by a global provider.
@immutable
class HomeFilter {
  /// The overview only previews this many recent files.
  static const overviewLimit = 3;

  final HomeSection section;

  /// Lower-cased, trimmed search text.
  final String query;
  final String category;

  const HomeFilter({
    this.section = HomeSection.home,
    this.query = '',
    this.category = EditorTemplates.allCategories,
  });

  /// Switching sections always starts from a clean search.
  HomeFilter selectSection(HomeSection section) => HomeFilter(section: section);

  HomeFilter search(String text) => HomeFilter(
        section: section,
        query: text.toLowerCase().trim(),
        category: category,
      );

  HomeFilter selectCategory(String category) =>
      HomeFilter(section: section, query: query, category: category);

  List<WorkspaceDocument> matchingDocuments(
          Iterable<WorkspaceDocument> documents) =>
      documents
          .where((document) => document.name.toLowerCase().contains(query))
          .toList();

  /// Matching documents by [Recency], without empty groups.
  Map<Recency, List<WorkspaceDocument>> groupedDocuments(
      Iterable<WorkspaceDocument> documents,
      {DateTime? now}) {
    final matches = matchingDocuments(documents);
    return {
      for (final recency in Recency.values)
        if (matches.any((d) => Recency.of(d.updatedAt, now: now) == recency))
          recency: [
            for (final document in matches)
              if (Recency.of(document.updatedAt, now: now) == recency) document,
          ],
    };
  }

  List<CodeTemplate> visibleTemplates(
          Iterable<CodeTemplate> templates) =>
      templates
          .where((template) =>
              (category == EditorTemplates.allCategories ||
                  template.category == category) &&
              '${template.title} ${template.description} ${template.category}'
                  .toLowerCase()
                  .contains(query))
          .toList();
}
