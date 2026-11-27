import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../models/complaint.dart';
import '../../../models/enums.dart';
import '../../../services/complaint_repository.dart';
import '../../../services/tts_service.dart';
import '../../onboarding/controller/settings_controller.dart';
import '../controller/demo_clock.dart';

class DemoView extends ConsumerWidget {
  const DemoView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final offset = ref.watch(demoClockProvider);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: ref.read(complaintRepositoryProvider).list(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <Complaint>[];
            final overdue = items.map((item) => displayComplaint(item, offset)).where((item) => item.status == ComplaintStatus.overdue);
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(l10n.demoTitle, style: ShText.h1),
                SpeakBar(text: l10n.demoBody, locale: locale),
                Text(l10n.clockNow(offset), style: ShText.bodyLg),
                const SizedBox(height: 16),
                ShButton(
                  label: l10n.advanceClock,
                  onPressed: () async {
                    ref.read(demoClockProvider.notifier).advance();
                    final next = items.map((item) => displayComplaint(item, offset + 21)).where((item) => item.status == ComplaintStatus.overdue);
                    final target = next.isEmpty ? null : next.reduce((a, b) => a.createdAt.isBefore(b.createdAt) ? a : b);
                    await ref.read(ttsServiceProvider).speak(l10n.appealQuestion, locale);
                    if (target != null && context.mounted) context.go('/appeal/${target.id}');
                  },
                ),
                const SizedBox(height: 12),
                ShButton(label: l10n.doneLabel, variant: ShButtonVariant.outline, onPressed: () => context.go('/')),
                const SizedBox(height: 16),
                for (final item in overdue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ShCard(child: Text('${item.referenceId}\n${item.titleFor(locale)}', style: ShText.body)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
