import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/lumi_value_format.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/analysis_header.dart';
import 'package:luminthor/features/editor/presentation/widgets/editor_chrome.dart';
import 'package:luminthor/shared/widgets/app_buttons.dart';
import 'package:luminthor/shared/widgets/app_surfaces.dart';
import 'package:luminthor/shared/widgets/glass_icon_button.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';
import 'package:luminthor/src/rust/interpreter.dart';
import 'package:luminthor/src/rust/interpreter/environment.dart';

/// Replays the execution step by step, with the memory of each step.
class DebuggerTab extends ConsumerWidget {
  const DebuggerTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editorProvider);
    final notifier = ref.read(editorProvider.notifier);
    final trace = state.compileResult?.executionTrace;

    if (trace == null || trace.isEmpty) {
      return AnalysisPlaceholder(
        icon: AppIcons.bug,
        text: trace == null
            ? 'Execute o código para acompanhar cada passo aqui.'
            : 'A execução não gerou passos. Veja os diagnósticos na aba Editor.',
      );
    }
    if (!state.isDebugging) {
      return AnalysisPlaceholder(
        icon: AppIcons.bug,
        text:
            'Veja seu programa rodar um passo de cada vez: o valor das variáveis, os escopos e a pilha de chamadas.',
        action: AppButton(
            label: 'Iniciar Depuração Passo a Passo',
            icon: AppIcons.playFilled,
            onPressed: notifier.startDebugging),
      );
    }

    final step = state.currentStep;
    if (step == null) return const SizedBox.shrink();
    final index = state.currentStepIndex;
    return LayoutBuilder(builder: (context, constraints) {
      final covered = MediaQuery.paddingOf(context);
      // Short screens scroll the step with the memory instead of pinning it.
      final pinStep = constraints.maxHeight - covered.vertical >= 420;
      final currentStep = _StepCard(key: ValueKey(index), step: step);
      const gap = EditorWindow.gap;
      return CustomScrollView(slivers: [
        // The memory scrolls behind the controls.
        PinnedHeaderSliver(
          child: Stack(children: [
            // Nothing shows in the crack between the title bar and the panel.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: covered.top + gap + AppRadius.lg,
              child: ScrollEdge(Alignment.topCenter,
                  solid:
                      (covered.top + gap) / (covered.top + gap + AppRadius.lg)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(gap, covered.top + gap, gap, 0),
              child: _Timeline(
                index: index,
                length: trace.length,
                onBack: notifier.stepBackward,
                onForward: notifier.stepForward,
                onSeek: notifier.goToStep,
                onStop: notifier.stopDebugging,
                step: pinStep ? currentStep : null,
              ),
            ),
          ]),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(14, 16, 14, covered.bottom + 16),
          sliver: SliverList.list(children: [
            if (!pinStep) ...[currentStep, const SizedBox(height: 16)],
            const GroupLabel('Memória'),
            for (final scope in step.scopes) _ScopeCard(scope: scope),
            const SizedBox(height: 12),
            const GroupLabel('Pilha de chamadas'),
            _CallStack(frames: step.callStack),
            const SizedBox(height: 20),
            const GroupLabel('Saída até aqui'),
            _StepOutput(output: state.visibleOutput),
          ]),
        ),
      ]);
    });
  }
}

/// Glass panel with the position in the trace and the controls that move it.
class _Timeline extends StatelessWidget {
  final int index;
  final int length;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final ValueChanged<int> onSeek;
  final VoidCallback onStop;

  /// The current step, when there is height to keep it in sight.
  final Widget? step;

  const _Timeline({
    required this.index,
    required this.length,
    required this.onBack,
    required this.onForward,
    required this.onSeek,
    required this.onStop,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final last = length - 1;
    return LiquidGlass(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      lens: GlassLens.panel,
      fill: t.glassPanel,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(children: [
            Expanded(
              child:
                  Text('Passo ${index + 1} de $length', style: AppText.label),
            ),
            GlassIconButton(
                icon: AppIcons.arrowLeft,
                tooltip: 'Voltar um passo',
                onPressed: index > 0 ? onBack : null),
            const SizedBox(width: 8),
            GlassIconButton(
                icon: AppIcons.arrowRight,
                tooltip: 'Avançar um passo',
                onPressed: index < last ? onForward : null),
            const SizedBox(width: 4),
            IconButton(
                tooltip: 'Parar depuração',
                onPressed: onStop,
                icon: Icon(AppIcons.x, color: t.inkMuted)),
          ]),
        ),
        Slider(
          value: index.toDouble(),
          // At both ends the thumb touches the margins of the panel.
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          max: last > 0 ? last.toDouble() : 1,
          divisions: last > 0 ? last : null,
          semanticFormatterCallback: (value) =>
              'Passo ${value.round() + 1} de $length',
          onChanged: last > 0 ? (value) => onSeek(value.round()) : null,
        ),
        if (step != null)
          Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: step),
      ]),
    );
  }
}

/// What the program did in the current step. It slides in on every change.
class _StepCard extends StatelessWidget {
  static const _actions = {
    'var_decl': 'Declaração de variável',
    'assignment': 'Atribuição',
    'if_eval': 'Condição de if',
    'while_check': 'Condição de while',
    'for_iter': 'Iteração de for',
    'fn_decl': 'Declaração de função',
    'fn_call': 'Chamada de função',
    'return': 'Retorno',
    'print': 'Impressão',
    'index_assignment': 'Atribuição a elemento',
    'read': 'Leitura de entrada',
    'break': 'Saída da repetição',
    'continue': 'Próxima iteração',
  };

  final ExecutionStep step;

  const _StepCard({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
            offset: Offset(12 * (1 - value), 0), child: child),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: t.voltSoft,
            borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
            spacing: 10,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(_actions[step.action] ?? step.action,
                  style: AppText.label.copyWith(
                      color: t.voltText, fontWeight: FontWeight.w700)),
              Text('Linha ${step.line}, Coluna ${step.column}',
                  style: AppText.caption.copyWith(color: t.ink)),
            ],
          ),
          const SizedBox(height: 4),
          Text(step.description, style: AppText.body.copyWith(color: t.ink)),
        ]),
      ),
    );
  }
}

/// Variables of one scope.
class _ScopeCard extends StatelessWidget {
  final ScopeSnapshot scope;

  const _ScopeCard({required this.scope});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final names = scope.variables.keys.toList()..sort();
    final label = scope.depth == 0
        ? 'Escopo global'
        : scope.isFunctionScope
            ? 'Escopo de função (nível ${scope.depth})'
            : 'Escopo de bloco (nível ${scope.depth})';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(AppIcons.memoryStick, size: 18, color: t.inkMuted),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: AppText.label)),
          ]),
          const SizedBox(height: 4),
          if (names.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('Nenhuma variável declarada neste escopo.',
                  style: AppText.caption.copyWith(color: t.inkMuted)),
            ),
          for (final name in names)
            _Variable(
                name: name,
                value: scope.variables[name]!,
                divider: name != names.first),
        ]),
      ),
    );
  }
}

class _Variable extends StatelessWidget {
  final String name;
  final Value value;
  final bool divider;

  const _Variable(
      {required this.name, required this.value, required this.divider});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = switch (value) {
      Value_Int() || Value_Float() => t.synNumber,
      Value_String() => t.synString,
      Value_Bool() || Value_Null() => t.synKeyword,
      Value_Array() => t.synType,
      Value_Function() => t.synFunction,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          border: divider
              ? Border(top: BorderSide(color: t.line))
              : const Border()),
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              flex: 2,
              child: Text(name,
                  style: AppText.code.copyWith(
                      fontSize: 13, color: t.ink, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Text(formatLumiValue(value),
                  style: AppText.code.copyWith(fontSize: 13, color: color)),
            ),
            const SizedBox(width: 8),
            Text(lumiTypeName(value),
                style: AppText.caption.copyWith(color: t.inkMuted)),
          ]),
    );
  }
}

/// Functions being executed, with the current one on top.
class _CallStack extends StatelessWidget {
  /// The engine's name for the code outside any function.
  static const _mainFrame = '<main>';

  final List<String> frames;

  const _CallStack({required this.frames});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final names =
        frames.isEmpty ? const [_mainFrame] : frames.reversed.toList();
    return Column(children: [
      for (final (index, name) in names.indexed)
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
                color: index == 0 ? t.volt : t.line,
                width: index == 0 ? 1.5 : 1),
          ),
          child: Row(children: [
            Icon(index == 0 ? AppIcons.cornerDownRight : AppIcons.layers,
                size: 16, color: index == 0 ? t.voltText : t.inkMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(name == _mainFrame ? 'Programa principal' : name,
                  style: (name == _mainFrame ? AppText.label : AppText.code)
                      .copyWith(color: index == 0 ? t.ink : t.inkMuted)),
            ),
            if (index == 0)
              Text('executando agora',
                  style: AppText.caption.copyWith(color: t.inkMuted)),
          ]),
        ),
    ]);
  }
}

class _StepOutput extends StatelessWidget {
  final String output;

  const _StepOutput({required this.output});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: t.surface2, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: output.isEmpty
          ? Text('Nada foi impresso até este passo.',
              style: AppText.caption.copyWith(color: t.inkMuted))
          : Text(output,
              style: AppText.code
                  .copyWith(fontSize: 13, height: 20 / 13, color: t.ink)),
    );
  }
}
