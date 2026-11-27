import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'l10n/app_localizations.dart';
import '../models/enums.dart';

IconData categoryIcon(String category) => switch (category) {
      'water_supply' => LucideIcons.droplets,
      'sanitation' => LucideIcons.trash2,
      'roads' => LucideIcons.construction,
      'streetlights' => LucideIcons.lamp,
      'drainage' => LucideIcons.waves,
      'electricity' => LucideIcons.zap,
      'ration' => LucideIcons.wheat,
      'aadhaar' => LucideIcons.fingerprint,
      'pension' => LucideIcons.wallet,
      'police' => LucideIcons.shield,
      _ => LucideIcons.helpCircle,
    };

String categoryLabel(AppLocalizations l10n, String category) => switch (category) {
      'water_supply' => l10n.categoryWater,
      'sanitation' => l10n.categorySanitation,
      'roads' => l10n.categoryRoads,
      'streetlights' => l10n.categoryStreetlights,
      'drainage' => l10n.categoryDrainage,
      'electricity' => l10n.categoryElectricity,
      'ration' => l10n.categoryRation,
      'aadhaar' => l10n.categoryAadhaar,
      'pension' => l10n.categoryPension,
      'police' => l10n.categoryPolice,
      _ => l10n.categoryOther,
    };

String statusLabel(AppLocalizations l10n, ComplaintStatus status) => switch (status) {
      ComplaintStatus.inProgress => l10n.statusInProgress,
      ComplaintStatus.overdue => l10n.statusOverdue,
      ComplaintStatus.appealed => l10n.statusAppealed,
      ComplaintStatus.resolved => l10n.statusResolved,
      ComplaintStatus.closed => l10n.statusResolved,
      ComplaintStatus.draft => l10n.statusFiled,
      ComplaintStatus.filed => l10n.statusFiled,
    };
