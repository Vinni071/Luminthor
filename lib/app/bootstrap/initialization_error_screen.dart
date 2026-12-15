import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';

/// Shown instead of the router when storage or the Rust engine failed to load.
class InitializationErrorScreen extends StatelessWidget {
  final String error;

  const InitializationErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.s5),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                      color: t.dangerSoft,
                      borderRadius: BorderRadius.circular(AppRadius.lg)),
                  child:
                      Icon(AppIcons.triangleAlert, color: t.danger, size: 30),
                ),
                const SizedBox(height: AppSpace.s4),
                const Text('Não foi possível iniciar o Luminthor',
                    textAlign: TextAlign.center, style: AppText.title),
                const SizedBox(height: AppSpace.s2),
                Text(
                    'Feche o app e abra de novo. Seus arquivos continuam salvos.',
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: t.inkMuted)),
                const SizedBox(height: AppSpace.s5),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.s4),
                  decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: t.line)),
                  child: SelectableText(error,
                      style: AppText.codeSmall.copyWith(color: t.ink)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
