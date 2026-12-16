import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Circular accent button that rotates 180° on each swap.
class SwapButton extends StatelessWidget {
  const SwapButton({super.key, required this.turns, required this.onPressed});

  /// Number of swaps so far; each one adds half a turn.
  final int turns;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final metrivo = context.metrivo;

    return Tooltip(
      message: 'Swap units',
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: metrivo.accent.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: metrivo.accent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const Key('swap-button'),
            onTap: () {
              HapticFeedback.selectionClick();
              onPressed();
            },
            child: SizedBox(
              width: 56,
              height: 56,
              child: AnimatedRotation(
                turns: turns * 0.5,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutBack,
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 28,
                  color: metrivo.onAccent,
                  semanticLabel: 'Swap units',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
