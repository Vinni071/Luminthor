import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';

/// "From idea to execution" onboarding dialog.
class HomeGuideDialog extends StatelessWidget {
  const HomeGuideDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Da ideia à execução'),
      content: const SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _GuideStep(
                icon: AppIcons.codeXml,
                title: 'Escreva em Lumi',
                description:
                    'Crie um arquivo ou escolha um template para começar.'),
            SizedBox(height: 18),
            _GuideStep(
                icon: AppIcons.play,
                title: 'Execute e explore',
                description:
                    'Toque em Executar. Veja a saída no console, e os tokens e a árvore de sintaxe nas abas do editor.'),
            SizedBox(height: 18),
            _GuideStep(
                icon: AppIcons.bug,
                title: 'Entenda cada passo',
                description:
                    'Na aba Trace, acompanhe as variáveis e avance pela execução do programa.'),
          ]),
        ),
      ),
      actions: [
        FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vamos começar'))
      ],
    );
  }
}

class _GuideStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _GuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      IconTile(icon, highlighted: true),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: AppText.label
                  .copyWith(color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 2),
          Text(description, style: AppText.body.copyWith(fontSize: 14)),
        ]),
      ),
    ]);
  }
}
