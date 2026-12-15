import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/home/presentation/viewmodels/home_filter.dart';
import 'package:luminthor/features/home/presentation/widgets/home_search_field.dart';
import 'package:luminthor/features/home/presentation/widgets/home_section_view.dart';
import 'package:luminthor/features/home/presentation/widgets/template_preview_sheet.dart';
import 'package:luminthor/features/templates/domain/editor_templates.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/lumi_code_view.dart';

/// Library of starter programs, filtered by category or by text.
class TemplatesSection extends StatefulWidget {
  final HomeFilter filter;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<CodeTemplate> onUse;

  const TemplatesSection({
    super.key,
    required this.filter,
    required this.onSearch,
    required this.onSelectCategory,
    required this.onUse,
  });

  @override
  State<TemplatesSection> createState() => _TemplatesSectionState();
}

class _TemplatesSectionState extends State<TemplatesSection> {
  bool _searching = false;

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) widget.onSearch('');
  }

  Future<void> _preview(CodeTemplate template) async {
    final use = await showTemplatePreview(context, template);
    if (use && mounted) widget.onUse(template);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final filter = widget.filter;
    final browsing = filter.query.isEmpty &&
        filter.category == EditorTemplates.allCategories;
    final templates = [
      for (final template in filter.visibleTemplates(EditorTemplates.templates))
        if (!browsing || template != EditorTemplates.featured) template,
    ];
    return HomeSectionView(
      key: const ValueKey('home-section-2'),
      children: [
        ScreenTitle('Templates', actions: [
          AppTileButton(
              icon: _searching ? AppIcons.x : AppIcons.search,
              tooltip: _searching ? 'Fechar busca' : 'Buscar templates',
              onPressed: _toggleSearch),
        ]),
        if (_searching) ...[
          const SizedBox(height: AppSpace.s1),
          HomeSearchField(
              hint: 'Buscar templates',
              autofocus: true,
              onChanged: widget.onSearch),
          const SizedBox(height: AppSpace.s2),
        ],
        // Chips scroll under the page margins, up to the screen edges.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(children: [
            for (final category in EditorTemplates.categories)
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.s2),
                child: AppChip(
                    label: category,
                    selected: filter.category == category,
                    onTap: () => widget.onSelectCategory(category)),
              ),
          ]),
        ),
        const SizedBox(height: AppSpace.s3),
        if (browsing) ...[
          _FeaturedTemplate(
            template: EditorTemplates.featured,
            onUse: () => widget.onUse(EditorTemplates.featured),
            onPreview: () => _preview(EditorTemplates.featured),
          ),
          const SizedBox(height: AppSpace.s3),
        ],
        SectionHeading(
          browsing ? 'Para começar' : 'Resultados',
          trailing: Text(
              '${templates.length} '
              '${templates.length == 1 ? 'modelo' : 'modelos'}',
              style: AppText.label.copyWith(fontSize: 13, color: t.inkMuted)),
        ),
        if (templates.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
            child: Text(
                'Nenhum template encontrado. Experimente outro termo ou categoria.',
                style: AppText.body.copyWith(color: t.inkMuted)),
          )
        else
          _TemplateGrid(templates: templates, onTap: _preview),
      ],
    );
  }
}

class _FeaturedTemplate extends StatelessWidget {
  final CodeTemplate template;
  final VoidCallback onUse;
  final VoidCallback onPreview;

  const _FeaturedTemplate({
    required this.template,
    required this.onUse,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Enlarged text needs the whole card.
    final showCode = MediaQuery.textScalerOf(context).scale(10) <= 13;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onPreview,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppBadge('Destaque',
                        icon: AppIcons.starFilled, tone: BadgeTone.volt),
                    const SizedBox(height: AppSpace.s2),
                    Text(template.title, style: AppText.heading),
                    const SizedBox(height: AppSpace.s1),
                    Text(template.description,
                        style: AppText.caption.copyWith(color: t.inkMuted)),
                    const SizedBox(height: AppSpace.s3),
                    AppButton(
                        label: 'Usar',
                        icon: AppIcons.plus,
                        small: true,
                        onPressed: onUse),
                  ]),
            ),
          ),
          if (showCode)
            Expanded(
              flex: 3,
              child: ExcludeSemantics(
                child: Container(
                  color: t.volt,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  child: Text(template.snippet,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: AppText.codeSmall.copyWith(
                          color: t.onVolt, fontSize: 10.5, height: 15 / 10.5)),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _TemplateGrid extends StatelessWidget {
  final List<CodeTemplate> templates;
  final ValueChanged<CodeTemplate> onTap;

  const _TemplateGrid({required this.templates, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return LayoutBuilder(builder: (context, constraints) {
      final columns =
          (constraints.maxWidth / scale / 210).ceil().clamp(1, 4).toInt();
      return Column(children: [
        for (var row = 0; row < templates.length; row += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s3),
            child: IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + columns; i++) ...[
                      if (i > row) const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: i < templates.length
                            ? _TemplateCard(
                                template: templates[i],
                                onTap: () => onTap(templates[i]))
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ]),
            ),
          ),
      ]);
    });
  }
}

class _TemplateCard extends StatelessWidget {
  final CodeTemplate template;
  final VoidCallback onTap;

  const _TemplateCard({required this.template, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 102,
            child: ColoredBox(
              color: t.surface2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 0, 0),
                child: MediaQuery.withNoTextScaling(
                  child: Text.rich(
                    highlightLumi(template.snippet, t,
                        style: AppText.codeSmall.copyWith(
                            color: t.ink, fontSize: 10.5, height: 15 / 10.5)),
                    softWrap: false,
                    overflow: TextOverflow.clip,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(template.title, style: AppText.label),
                  const SizedBox(height: 8),
                  AppBadge(template.category),
                ]),
          ),
        ),
      ]),
    );
  }
}
