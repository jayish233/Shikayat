import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/app_localizations.dart';
import '../theme/sh_theme.dart';

/// Home, complaints, and help. Shown only on those two list screens.
class ShTabBar extends StatelessWidget {
  const ShTabBar({super.key, required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: ShColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _tab(context, LucideIcons.house, l10n.tabHome, current == 'home', () => context.go('/')),
              _tab(context, LucideIcons.clipboardList, l10n.tabComplaints, current == 'complaints', () => context.go('/complaints')),
              _tab(context, LucideIcons.lifeBuoy, l10n.tabHelp, false, () => context.go('/emergency')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, IconData icon, String label, bool selected, VoidCallback onTap) {
    final color = selected ? ShColors.primary : ShColors.mutedForeground;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(label, style: ShText.label.copyWith(color: color, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
