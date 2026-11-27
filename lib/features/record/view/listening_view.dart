import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../core/widgets/waveform.dart';
import '../../complaint/controller/complaint_flow_controller.dart';
import '../../onboarding/controller/settings_controller.dart';

class ListeningView extends ConsumerStatefulWidget {
  const ListeningView({super.key});

  @override
  ConsumerState<ListeningView> createState() => _ListeningViewState();
}

class _ListeningViewState extends ConsumerState<ListeningView> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final flow = ref.watch(complaintFlowProvider);
    final elapsed = DateTime.now().difference(flow.startedAt ?? DateTime.now());
    final clock = '${elapsed.inMinutes}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    final said = flow.transcript.trim().isEmpty ? '…' : flow.transcript;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(clock, style: ShText.mono.copyWith(color: ShColors.primary, fontSize: 22)),
              SpeakBar(text: l10n.listeningTitle, locale: locale),
              Text(l10n.listeningHint, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
              const SizedBox(height: 24),
              Waveform(amplitude: flow.amplitude),
              const SizedBox(height: 24),
              ShCard(
                color: ShColors.muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.youSaid, style: ShText.label.copyWith(color: ShColors.mutedForeground)),
                    const SizedBox(height: 8),
                    Text(said, style: ShText.bodyLg),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ShButton(
                      label: l10n.again,
                      variant: ShButtonVariant.ghost,
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        ref.read(complaintFlowProvider.notifier).restartComplaint();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ShButton(
                      label: l10n.doneSpeaking,
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        ref.read(complaintFlowProvider.notifier).finishListening();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
