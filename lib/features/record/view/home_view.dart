import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/category_style.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sh_badge.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/sh_logo.dart';
import '../../../core/widgets/sh_tab_bar.dart';
import '../../../models/complaint.dart';
import '../../../models/enums.dart';
import '../../../services/complaint_repository.dart';
import '../../complaint/controller/complaint_flow_controller.dart';
import '../../demo/controller/demo_clock.dart';
import '../../my_complaints/complaint_list.dart';
import '../../onboarding/controller/settings_controller.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final offset = ref.watch(demoClockProvider);
    return FutureBuilder(
      future: ref.read(complaintRepositoryProvider).list(),
      builder: (context, snapshot) {
        final items = visibleComplaints(snapshot.data ?? const [], offset, ComplaintFilter.all);
        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    Row(
                      children: [
                        ShLogo(height: 40, onLongPress: () => context.go('/demo')),
                        const Spacer(),
                        _LocaleChip(locale: locale),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.greeting, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
                    const SizedBox(height: 4),
                    Text(l10n.homeTitle, style: ShText.display),
                    const SizedBox(height: 4),
                    Text(l10n.homeSubtitle, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
                    const SizedBox(height: 8),
                    Center(
                      child: MicButton(
                        visual: MicVisual.idle,
                        label: l10n.startSpeaking,
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          ref.read(complaintFlowProvider.notifier).startComplaint();
                        },
                      ),
                    ),
                    Center(child: Text(l10n.startSpeaking, style: ShText.label.copyWith(color: ShColors.primary))),
                    const SizedBox(height: 8),
                    Text(l10n.exampleHint, style: ShText.body.copyWith(color: ShColors.mutedForeground), textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: Text(l10n.recentComplaints, style: ShText.h2)),
                        TextButton(onPressed: () => context.go('/complaints'), child: Text(l10n.seeAll, style: ShText.label.copyWith(color: ShColors.primary))),
                      ],
                    ),
                    for (final item in items.take(3)) ...[
                      _RecentCard(item: item, locale: locale),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
              const ShTabBar(current: 'home'),
            ],
          ),
        );
      },
    );
  }
}

class _LocaleChip extends StatelessWidget {
  const _LocaleChip({required this.locale});
  final String locale;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: const BorderSide(color: ShColors.border),
      ),
      child: InkWell(
        onTap: () => context.go('/language'),
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(locale.toUpperCase(), style: ShText.label),
        ),
      ),
    );
  }
}

class _RecentCard extends ConsumerWidget {
  const _RecentCard({required this.item, required this.locale});
  final Complaint item;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final days = DateTime.now().add(Duration(days: ref.watch(demoClockProvider))).difference(item.createdAt).inDays;
    final when = days <= 0 ? l10n.today : l10n.daysAgo(days);
    final overdue = item.status == ComplaintStatus.overdue;
    return ShCard(
      borderColor: overdue ? ShColors.warning : ShColors.border,
      onTap: () => context.go(overdue ? '/appeal/${item.id}' : '/complaints/${item.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(categoryIcon(item.category), color: ShColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(item.titleFor(locale), style: ShText.label)),
              ShBadge(label: statusLabel(l10n, item.status), status: item.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('$when · ${item.departmentFor(locale)}', style: ShText.body.copyWith(color: ShColors.mutedForeground, fontSize: 15)),
        ],
      ),
    );
  }
}
