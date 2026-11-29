import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/actions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../services/tts_service.dart';
import '../../onboarding/controller/settings_controller.dart';
import '../controller/complaint_flow_controller.dart';

class SuccessView extends ConsumerWidget {
  const SuccessView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final saved = ref.watch(complaintFlowProvider).saved;
    if (saved == null) return const Scaffold(body: SizedBox.shrink());
    final date = DateFormat.yMMMd(locale).format(saved.dueAt);
    final formal = '${saved.referenceId}\n${saved.formalComplaintLocal}\n\n${saved.formalComplaintEn}\n\n${l10n.savedBody}';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: ShColors.successTint, shape: BoxShape.circle),
                child: const Icon(LucideIcons.checkCircle2, color: ShColors.success, size: 40),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.savedTitle, style: ShText.display, textAlign: TextAlign.center),
            SpeakBar(text: l10n.savedBody, locale: locale),
            const SizedBox(height: 8),
            ShCard(
              child: Row(
                children: [
                  Expanded(child: Text(saved.referenceId, style: ShText.mono.copyWith(fontSize: 20, color: ShColors.foreground))),
                  TextButton(
                    onPressed: () => copyAndToast(context, saved.referenceId, l10n.copied),
                    child: Text(l10n.copyNumber, style: ShText.label.copyWith(color: ShColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _line(l10n.departmentLabel, saved.departmentFor(locale)),
            _line(l10n.portalLabel, saved.portalName),
            _line(l10n.remindOn(date), ''),
            const SizedBox(height: 16),
            ShButton(
              label: l10n.copyLabel,
              icon: LucideIcons.copy,
              onPressed: () => copyAndToast(context, formal, l10n.copied),
            ),
            const SizedBox(height: 12),
            ShButton(
              label: l10n.sendOnPortal,
              variant: ShButtonVariant.outline,
              onPressed: () async {
                final opened = await openExternal(Uri.parse(saved.portalUrl ?? 'https://pgportal.gov.in/'));
                if (!opened && context.mounted) {
                  ref.read(ttsServiceProvider).speak(l10n.pleaseRepeat, locale);
                }
              },
            ),
            const SizedBox(height: 12),
            ShButton(
              label: l10n.doneLabel,
              variant: ShButtonVariant.secondary,
              onPressed: () async {
                await ref.read(complaintFlowProvider.notifier).reset();
                if (context.mounted) context.go('/');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(value.isEmpty ? label : '$label · $value', style: ShText.body),
    );
  }
}
