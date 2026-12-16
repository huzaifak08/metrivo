import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/converter_controller.dart';
import '../theme/app_theme.dart';
import 'swap_button.dart';
import 'unit_picker_sheet.dart';

/// The main From → To converter card.
class ConverterCard extends StatelessWidget {
  const ConverterCard({
    super.key,
    required this.controller,
    required this.textController,
    required this.focusNode,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onCopy,
  });

  final ConverterController controller;
  final TextEditingController textController;
  final FocusNode focusNode;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final metrivo = context.metrivo;
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: metrivo.cardGradient,
        ),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: metrivo.cardShadow,
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FromSection(
              controller: controller,
              textController: textController,
              focusNode: focusNode,
              onPickUnit: onPickFrom,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  const SizedBox(width: 16),
                  SwapButton(
                    turns: controller.swapCount,
                    onPressed: controller.swap,
                  ),
                  const SizedBox(width: 16),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
            _ToSection(
              controller: controller,
              onPickUnit: onPickTo,
              onCopy: onCopy,
            ),
            const SizedBox(height: 16),
            _FormulaHint(text: controller.formulaHint),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: context.metrivo.muted),
    );
  }
}

class _FromSection extends StatelessWidget {
  const _FromSection({
    required this.controller,
    required this.textController,
    required this.focusNode,
    required this.onPickUnit,
  });

  final ConverterController controller;
  final TextEditingController textController;
  final FocusNode focusNode;
  final VoidCallback onPickUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allowNegative = controller.category.allowsNegative;
    final hasText = controller.input.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('FROM'),
        const SizedBox(height: 8),
        TextField(
          key: const Key('input-field'),
          controller: textController,
          focusNode: focusNode,
          onChanged: controller.setInput,
          onTapOutside: (_) => focusNode.unfocus(),
          keyboardType: TextInputType.numberWithOptions(
            decimal: true,
            signed: allowNegative,
          ),
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(24),
            NumberInputFormatter(allowNegative: allowNegative),
          ],
          style: theme.textTheme.displaySmall?.copyWith(
            color: scheme.onSurface,
          ),
          cursorColor: scheme.primary,
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: theme.textTheme.displaySmall?.copyWith(
              color: scheme.onSurface.withValues(alpha: 0.25),
            ),
            suffixIconConstraints: const BoxConstraints(minHeight: 40),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (allowNegative)
                  IconButton(
                    tooltip: 'Toggle sign',
                    onPressed: controller.toggleSign,
                    icon: const Icon(Icons.exposure_rounded),
                  ),
                AnimatedOpacity(
                  opacity: hasText ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: IconButton(
                    key: const Key('clear-button'),
                    tooltip: 'Clear',
                    onPressed: hasText ? controller.clear : null,
                    icon: const Icon(Icons.cancel_rounded),
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        UnitPickerButton(unit: controller.from, onTap: onPickUnit),
      ],
    );
  }
}

class _ToSection extends StatelessWidget {
  const _ToSection({
    required this.controller,
    required this.onPickUnit,
    required this.onCopy,
  });

  final ConverterController controller;
  final VoidCallback onPickUnit;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = controller.formattedResult;
    final base = text.length > 13
        ? theme.textTheme.headlineMedium
        : theme.textTheme.displaySmall;
    final style = base?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      fontFeatures: AppTheme.tabular,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: _SectionLabel('TO')),
            IconButton(
              key: const Key('copy-button'),
              tooltip: 'Copy result',
              visualDensity: VisualDensity.compact,
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 20),
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
        Semantics(
          label: 'Result',
          child: SizedBox(
            key: const Key('result-display'),
            width: double.infinity,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: SelectableText(
                text,
                key: ValueKey(text),
                style: style,
                onTap: onCopy,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        UnitPickerButton(unit: controller.to, onTap: onPickUnit),
      ],
    );
  }
}

class _FormulaHint extends StatelessWidget {
  const _FormulaHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = context.metrivo.muted;
    return Row(
      children: [
        Icon(Icons.functions_rounded, size: 16, color: muted),
        const SizedBox(width: 8),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [...previous, ?current],
            ),
            child: Text(
              text,
              key: ValueKey(text),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: muted, fontFeatures: AppTheme.tabular),
            ),
          ),
        ),
      ],
    );
  }
}

/// Accepts only numeric text: digits, one decimal point, an optional
/// exponent, and (when allowed) a leading minus sign. Rejected edits keep the
/// previous value, so bad input can never reach the converter.
class NumberInputFormatter extends TextInputFormatter {
  NumberInputFormatter({required this.allowNegative})
    : _pattern = RegExp(
        allowNegative
            ? r'^-?\d*\.?\d*([eE][-+]?\d*)?$'
            : r'^\d*\.?\d*([eE][-+]?\d*)?$',
      );

  final bool allowNegative;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Some keyboards insert a comma as the decimal separator.
    final text = newValue.text.replaceAll(',', '.');
    if (_pattern.hasMatch(text)) {
      return newValue.copyWith(text: text);
    }
    return oldValue;
  }
}
