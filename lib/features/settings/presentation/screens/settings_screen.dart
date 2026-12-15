import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:luminthor/app/router/app_routes.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/settings/presentation/widgets/settings_content.dart';

/// Settings as a page of its own, so the editor can return to the open file.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.only(
                  top: AppSpace.s2,
                  bottom: AppSpace.s5 + MediaQuery.paddingOf(context).bottom),
              children: [
                Row(children: [
                  IconButton(
                    tooltip: 'Voltar',
                    icon: const Icon(AppIcons.chevronLeft, size: 24),
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.home),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Semantics(
                        header: true,
                        child:
                            const Text('Configurações', style: AppText.title)),
                  ),
                ]),
                const SizedBox(height: AppSpace.s4),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpace.s4),
                  child: SettingsContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
