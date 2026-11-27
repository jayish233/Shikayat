import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/category_style.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../core/widgets/waveform.dart';
import '../../../models/enums.dart';
import '../../onboarding/controller/settings_controller.dart';
import '../controller/complaint_flow_controller.dart';

class FollowUpView extends ConsumerWidget {
  const FollowUpView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final flow = ref.watch(complaintFlowProvider);
    final analysis = flow.analysis;
    final question = analysis?.followUpQuestionLocal ?? l10n.pleaseRepeat;
    final current = (flow.followUpsAsked + 1).clamp(1, 3);
    final total = flow.followUpsAsked >= 2 ? 3 : 2;
    final listening = flow.step == ComplaintFlowStep.recording;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.questionProgress(current, total), style: ShText.label.copyWith(color: ShColors.primary)),
              const SizedBox(height: 8),
              Text(l10n.understood, style: ShText.h1),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (analysis != null) _chip(categoryLabel(l10n, analysis.category)),
                  if (analysis?.locationText != null) _chip(analysis!.locationText!),
                  if (analysis?.sinceWhen != null) _chip(analysis!.sinceWhen!),
                ],
              ),
              const SizedBox(height: 16),
              ShCard(
                color: ShColors.primarySoft,
                borderColor: ShColors.primaryTint,
                child: SpeakBar(text: question, locale: locale),
              ),
              const Spacer(),
              if (listening) ...[
                Waveform(amplitude: flow.amplitude),
                const SizedBox(height: 8),
                Text(flow.transcript.isEmpty ? l10n.sayAnswer : flow.transcript, style: ShText.bodyLg),
              ],
              Center(
                child: MicButton(
                  visual: listening ? MicVisual.listening : MicVisual.idle,
                  label: l10n.sayAnswer,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    final notifier = ref.read(complaintFlowProvider.notifier);
                    if (listening) {
                      notifier.finishListening();
                    } else {
                      notifier.startFollowUp();
                    }
                  },
                ),
              ),
              ShButton(
                label: l10n.skipAnswer,
                variant: ShButtonVariant.ghost,
                onPressed: () => ref.read(complaintFlowProvider.notifier).skipFollowUp(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: ShColors.muted, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: ShText.label),
    );
  }
}
