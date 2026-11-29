import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/category_style.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/confirm_pair.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../models/enums.dart';
import '../../onboarding/controller/settings_controller.dart';
import '../controller/complaint_flow_controller.dart';

class SummaryView extends ConsumerStatefulWidget {
  const SummaryView({super.key});

  @override
  ConsumerState<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends ConsumerState<SummaryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final step = ref.read(complaintFlowProvider).step;
      if (step == ComplaintFlowStep.summary) {
        ref.read(complaintFlowProvider.notifier).startConfirm();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final analysis = ref.watch(complaintFlowProvider).analysis;
    if (analysis == null) return const Scaffold(body: SizedBox.shrink());
    final formal = locale == 'en' ? analysis.formalComplaintEn : analysis.formalComplaintLocal;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                ShIconButton(icon: LucideIcons.arrowLeft, label: l10n.cancelLabel, onPressed: () => context.go('/')),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.summaryEyebrow, style: ShText.h2)),
              ],
            ),
            const SizedBox(height: 12),
            SpeakBar(text: analysis.spokenSummaryLocal, locale: locale),
            const SizedBox(height: 8),
            ShCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(categoryIcon(analysis.category), color: ShColors.primary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(analysis.subIssue ?? categoryLabel(l10n, analysis.category), style: ShText.h2)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (analysis.urgency.name != 'normal')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: ShColors.warningTint, borderRadius: BorderRadius.circular(99)),
                          child: Text(analysis.urgency.name, style: ShText.label.copyWith(color: ShColors.warning)),
                        ),
                      ),
                    ),
                  _row(l10n.departmentLabel, analysis.department),
                  _row(l10n.placeLabel, analysis.locationText ?? l10n.notSaid),
                  _row(l10n.sinceLabel, analysis.sinceWhen ?? l10n.notSaid),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ShCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.fileText, color: ShColors.zinc),
                      const SizedBox(width: 8),
                      Text(l10n.formalLabel, style: ShText.label),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(formal, style: ShText.body),
                  const Divider(height: 24),
                  Text(analysis.formalComplaintEn, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ConfirmPair(
              noLabel: l10n.noLabel,
              yesLabel: l10n.yesSend,
              onNo: () => ref.read(complaintFlowProvider.notifier).rejectSummary(),
              onYes: () => ref.read(complaintFlowProvider.notifier).confirmSummary(),
            ),
            const SizedBox(height: 8),
            Center(child: Text(l10n.orSayYesNo, style: ShText.body.copyWith(color: ShColors.mutedForeground))),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: ShText.body.copyWith(color: ShColors.mutedForeground))),
          Expanded(child: Text(value, style: ShText.body)),
        ],
      ),
    );
  }
}
