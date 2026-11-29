import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/actions.dart';
import '../../../core/category_style.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_badge.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/status_timeline.dart';
import '../../../services/tts_service.dart';
import '../../../models/complaint.dart';
import '../../../models/enums.dart';
import '../../../services/complaint_repository.dart';
import '../../demo/controller/demo_clock.dart';
import '../../onboarding/controller/settings_controller.dart';

class ComplaintDetailView extends ConsumerWidget {
  const ComplaintDetailView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    return FutureBuilder(
      future: Future.wait([
        ref.read(complaintRepositoryProvider).list(),
        ref.read(complaintRepositoryProvider).eventsFor(id),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final items = snapshot.data![0] as List<Complaint>;
        final events = snapshot.data![1] as List<ComplaintEvent>;
        final matches = items.where((item) => item.id == id);
        final stored = matches.isEmpty ? null : matches.first;
        if (stored == null) return Scaffold(body: Center(child: Text(l10n.noComplaints)));
        final item = displayComplaint(stored, ref.watch(demoClockProvider));
        final steps = [
          for (final event in events)
            TimelineStep(
              title: event.textFor(locale),
              detail: DateFormat.yMMMd(locale).format(event.createdAt),
              current: false,
            ),
          if (item.status == ComplaintStatus.overdue)
            TimelineStep(title: l10n.timelineOverdue, detail: l10n.statusOverdue, current: true),
        ];
        final formal = locale == 'en' ? item.formalComplaintEn : item.formalComplaintLocal;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    ShIconButton(
                      icon: LucideIcons.arrowLeft,
                      label: l10n.cancelLabel,
                      onPressed: () => context.go('/complaints'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.titleFor(locale), style: ShText.h2)),
                    ShBadge(label: statusLabel(l10n, item.status), status: item.status),
                  ],
                ),
                const SizedBox(height: 12),
                ShCard(
                  child: Row(
                    children: [
                      Expanded(child: Text(item.referenceId, style: ShText.mono)),
                      TextButton(
                        onPressed: () => copyAndToast(context, item.referenceId, l10n.copied),
                        child: Text(l10n.copyNumber, style: ShText.label.copyWith(color: ShColors.primary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ShCard(child: StatusTimeline(steps: steps)),
                const SizedBox(height: 12),
                ShCard(child: Text(formal, style: ShText.body)),
                const SizedBox(height: 12),
                ShButton(
                  label: l10n.listenStatus,
                  variant: ShButtonVariant.outline,
                  onPressed: () => ref.read(ttsServiceProvider).speak(
                        '${item.titleFor(locale)}. ${statusLabel(l10n, item.status)}',
                        locale,
                      ),
                ),
                if (item.status == ComplaintStatus.overdue) ...[
                  const SizedBox(height: 16),
                  ShButton(label: l10n.appeal, onPressed: () => context.go('/appeal/${item.id}')),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
