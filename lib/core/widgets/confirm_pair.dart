import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/sh_theme.dart';

class ConfirmPair extends StatelessWidget {
  const ConfirmPair({
    super.key,
    required this.noLabel,
    required this.yesLabel,
    required this.onNo,
    required this.onYes,
  });

  final String noLabel;
  final String yesLabel;
  final VoidCallback onNo;
  final VoidCallback onYes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _half(noLabel, LucideIcons.x, ShColors.destructive, onNo, filled: false)),
        const SizedBox(width: 12),
        Expanded(child: _half(yesLabel, LucideIcons.check, ShColors.success, onYes, filled: true)),
      ],
    );
  }

  Widget _half(String label, IconData icon, Color color, VoidCallback onTap, {required bool filled}) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        height: 72,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: filled ? color : Colors.white,
            foregroundColor: filled ? Colors.white : color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: filled ? color : ShColors.border),
            ),
            textStyle: ShText.label.copyWith(fontSize: 18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(icon, size: 24), const SizedBox(width: 8), Flexible(child: Text(label))],
          ),
        ),
      ),
    );
  }
}
