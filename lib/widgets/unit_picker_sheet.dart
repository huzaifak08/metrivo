import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/unit.dart';
import '../theme/app_theme.dart';

/// Shows a bottom sheet listing [units]; resolves to the picked unit or null.
Future<Unit?> showUnitPicker(
  BuildContext context, {
  required String title,
  required List<Unit> units,
  required Unit selected,
}) {
  return showModalBottomSheet<Unit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) =>
        UnitPickerSheet(title: title, units: units, selected: selected),
  );
}

class UnitPickerSheet extends StatelessWidget {
  const UnitPickerSheet({
    super.key,
    required this.title,
    required this.units,
    required this.selected,
  });

  final String title;
  final List<Unit> units;
  final Unit selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                12,
                0,
                12,
                16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: units.length,
              itemBuilder: (context, index) {
                final unit = units[index];
                final isSelected = unit.id == selected.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    selected: isSelected,
                    selectedTileColor: scheme.primary.withValues(alpha: 0.12),
                    selectedColor: scheme.onSurface,
                    leading: _SymbolBadge(
                      symbol: unit.symbol,
                      selected: isSelected,
                    ),
                    title: Text(unit.label, style: theme.textTheme.titleSmall),
                    subtitle: unit.note == null
                        ? null
                        : Text(
                            unit.note!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: context.metrivo.muted,
                            ),
                          ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: scheme.primary,
                          )
                        : null,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop(unit);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge({required this.symbol, required this.selected});

  final String symbol;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 48,
      height: 40,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          symbol,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Compact pill showing the current unit; opens the picker when tapped.
class UnitPickerButton extends StatelessWidget {
  const UnitPickerButton({super.key, required this.unit, required this.onTap});

  final Unit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surface.withValues(alpha: 0.7),
      shape: StadiumBorder(
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                unit.symbol,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  unit.name,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
