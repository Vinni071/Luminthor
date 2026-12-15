import 'package:flutter_test/flutter_test.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/core/utils/relative_date.dart';
import 'package:luminthor/features/editor/domain/source_search.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/features/workspace/domain/entities/workspace_document.dart';

void main() {
  List<WorkspaceDocument> documents(List<String> names) => [
        for (final name in names)
          WorkspaceDocument(
              id: name, name: name, source: '', updatedAt: DateTime(2026)),
      ];

  group('HomeFilter', () {
    test('search ignores case and surrounding spaces', () {
      final files = const HomeFilter(section: HomeSection.files)
          .search('  FATOR ')
          .matchingDocuments(documents(['meu-fatorial.lumi', 'ola.lumi']));
      expect(files.map((d) => d.name), ['meu-fatorial.lumi']);
      final templates = const HomeFilter(section: HomeSection.templates)
          .search('FATOR')
          .visibleTemplates(EditorTemplates.templates);
      expect(templates.map((t) => t.title), ['Repetições e fatorial']);
    });

    test('category narrows templates; switching section resets filters', () {
      final filter = const HomeFilter()
          .selectSection(HomeSection.templates)
          .selectCategory('Depuração');
      final templates = filter.visibleTemplates(EditorTemplates.templates);
      expect(templates, isNotEmpty);
      expect(templates.every((t) => t.category == 'Depuração'), isTrue);

      final reset = filter.search('x').selectSection(HomeSection.files);
      expect(reset.query, isEmpty);
      expect(reset.category, EditorTemplates.allCategories);
    });

    test('files are grouped by how recent they are, without empty groups', () {
      final now = DateTime(2026, 11, 10, 12);
      WorkspaceDocument file(String name, DateTime updatedAt) =>
          WorkspaceDocument(
              id: name, name: name, source: '', updatedAt: updatedAt);
      final groups = const HomeFilter().groupedDocuments([
        file('agora', now),
        file('cedo', DateTime(2026, 11, 10)),
        file('ontem', DateTime(2026, 11, 9, 23)),
      ], now: now);
      expect(
          groups.map((recency, files) =>
              MapEntry(recency, files.map((f) => f.name).toList())),
          {
            Recency.today: ['agora', 'cedo'],
            Recency.thisWeek: ['ontem'],
          });
      expect(Recency.of(DateTime(2026, 10, 1), now: now), Recency.older);
    });

    test('every template category is offered as a filter', () {
      for (final template in EditorTemplates.templates) {
        expect(EditorTemplates.categories, contains(template.category));
      }
    });
  });

  group('formatRelativeDate', () {
    final now = DateTime(2026, 11, 10, 12);

    test('formats recent and old dates', () {
      expect(formatRelativeDate(now, now: now), 'Agora');
      expect(
          formatRelativeDate(now.subtract(const Duration(minutes: 5)),
              now: now),
          'Há 5 min');
      expect(
          formatRelativeDate(now.subtract(const Duration(hours: 3)), now: now),
          'Há 3 h');
      expect(
          formatRelativeDate(now.subtract(const Duration(hours: 30)), now: now),
          'Ontem');
      expect(formatRelativeDate(DateTime(2026, 3, 4), now: now), '04/03/2026');
    });
  });

  group('countOccurrences', () {
    test('matches literal text case-insensitively', () {
      expect(countOccurrences('print(x); PRINT(y);', 'print'), 2);
      expect(countOccurrences('a.b axb', '.'), 1);
      expect(countOccurrences('(((', '('), 3);
      expect(countOccurrences('abc', '   '), 0);
    });
  });

  group('AppRoutes', () {
    test('builds typed locations', () {
      expect(AppRoutes.editorLocation(), '/editor');
      final fromLearning = AppRoutes.editorLocation(fromLearning: true);
      expect(AppRoutes.isFromLearning(Uri.parse(fromLearning)), isTrue);
      expect(AppRoutes.isFromLearning(Uri.parse('/editor')), isFalse);
      expect(AppRoutes.lessonLocation('primeiro-programa'),
          '/learn/lesson/primeiro-programa');
    });
  });
}
