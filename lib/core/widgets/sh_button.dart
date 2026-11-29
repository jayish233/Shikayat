import 'package:flutter/material.dart';

import '../theme/sh_theme.dart';

/// 44dp header control from the design board (back, replay, cancel).
class ShIconButton extends StatelessWidget {
  const ShIconButton({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: ShColors.border),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20, color: ShColors.foreground)),
        ),
      ),
    );
  }
}

enum ShButtonVariant { primary, secondary, outline, ghost, destructive }

class ShButton extends StatelessWidget {
  const ShButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ShButtonVariant.primary,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ShButtonVariant variant;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = switch (variant) {
      ShButtonVariant.primary => (ShColors.primary, Colors.white, ShColors.primary),
      ShButtonVariant.secondary => (ShColors.muted, ShColors.foreground, ShColors.muted),
      ShButtonVariant.outline => (Colors.white, ShColors.foreground, Colors.white),
      ShButtonVariant.ghost => (Colors.transparent, ShColors.foreground, Colors.transparent),
      ShButtonVariant.destructive => (ShColors.destructive, Colors.white, ShColors.destructive),
    };
    final side = variant == ShButtonVariant.outline || variant == ShButtonVariant.ghost
        ? const BorderSide(color: ShColors.border)
        : BorderSide.none;
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: 56,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: colors.$1,
            foregroundColor: colors.$2,
            disabledBackgroundColor: ShColors.muted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: side,
            ),
            textStyle: ShText.label,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 24), const SizedBox(width: 8)],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}
