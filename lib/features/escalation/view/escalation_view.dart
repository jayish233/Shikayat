import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/confirm_pair.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../core/widgets/status_timeline.dart';
import '../../../models/complaint.dart';
import '../../../services/appeal_draft.dart';
import '../../../services/complaint_repository.dart';
import '../../onboarding/controller/settings_controller.dart';

class EscalationView extends ConsumerWidget {
  const EscalationView({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    return FutureBuilder(
      future: ref.read(complaintRepositoryProvider).list(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <Complaint>[];
        final matches = items.where((row) => row.id == id);
        final item = matches.isEmpty ? null : matches.first;
        if (item == null) return Scaffold(body: Center(child: Text(l10n.noComplaints, style: ShText.body)));
        final draft = AppealDraft.fromComplaint(item);
        final text = locale == 'en' ? draft.english : draft.local;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    ShIconButton(icon: LucideIcons.arrowLeft, label: l10n.cancelLabel, onPressed: () => context.go('/complaints')),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.titleFor(locale), style: ShText.h2)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.referenceId, style: ShText.mono),
                const SizedBox(height: 8),
                ShCard(
                  color: ShColors.warningSoft,
                  borderColor: ShColors.warning,
                  child: Text(l10n.noReplyDays(21), style: ShText.bodyLg),
                ),
                const SizedBox(height: 12),
                SpeakBar(text: l10n.appealQuestion, locale: locale),
                ShCard(
                  child: StatusTimeline(
                    steps: [
                      TimelineStep(title: l10n.timelineFiled, detail: item.departmentFor(locale)),
                      TimelineStep(title: l10n.timelineNoUpdate, detail: item.referenceId),
                      TimelineStep(title: l10n.timelineOverdue, detail: l10n.statusOverdue, current: true),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(l10n.appealDraft, style: ShText.label),
                const SizedBox(height: 8),
                ShCard(child: Text(text, style: ShText.body)),
                const SizedBox(height: 20),
                ConfirmPair(
                  noLabel: l10n.notNow,
                  yesLabel: l10n.yesAppeal,
                  onNo: () => context.go('/complaints'),
                  onYes: () async {
                    await ref.read(complaintRepositoryProvider).markAppealed(id, draft.english, draft.local);
                    if (context.mounted) context.go('/complaints/$id');
                  },
                ),
                const SizedBox(height: 8),
                Center(child: Text(l10n.orSayYesNo, style: ShText.body.copyWith(color: ShColors.mutedForeground))),
              ],
            ),
          ),
        );
      },
    );
  }
}
