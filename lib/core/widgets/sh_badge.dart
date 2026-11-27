import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../theme/sh_theme.dart';

class ShBadge extends StatelessWidget {
  const ShBadge({super.key, required this.label, required this.status});

  final String label;
  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ComplaintStatus.resolved => ShColors.success,
      ComplaintStatus.overdue => ShColors.warning,
      ComplaintStatus.inProgress => ShColors.info,
      ComplaintStatus.appealed => ShColors.info,
      ComplaintStatus.draft => ShColors.mutedForeground,
      _ => ShColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: ShText.label.copyWith(color: color, fontSize: 14)),
    );
  }
}
