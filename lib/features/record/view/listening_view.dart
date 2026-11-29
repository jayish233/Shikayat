import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/waveform.dart';
import '../../complaint/controller/complaint_flow_controller.dart';
import '../../../services/tts_service.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = ref.read(settingsProvider).value?.locale ?? 'hi';
      ref.read(ttsServiceProvider).speak(AppLocalizations.of(context).listeningTitle, locale);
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
    final flow = ref.watch(complaintFlowProvider);
    final elapsed = DateTime.now().difference(flow.startedAt ?? DateTime.now());
    final clock = '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    final said = flow.transcript.trim().isEmpty ? '…' : flow.transcript;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ShIconButton(
                    icon: LucideIcons.x,
                    label: l10n.cancelLabel,
                    onPressed: () async {
                      await ref.read(complaintFlowProvider.notifier).reset();
                      if (context.mounted) context.go('/');
                    },
                  ),
                  const Spacer(),
                  Text(clock, style: ShText.mono.copyWith(color: ShColors.primary)),
                ],
              ),
              const SizedBox(height: 28),
              Text(l10n.recordingLabel, style: ShText.label.copyWith(color: ShColors.primary), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l10n.listeningTitle, style: ShText.display, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(l10n.listeningHint, style: ShText.body.copyWith(color: ShColors.mutedForeground), textAlign: TextAlign.center),
              const SizedBox(height: 28),
              Waveform(amplitude: flow.amplitude),
              const SizedBox(height: 28),
              ShCard(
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
                      variant: ShButtonVariant.outline,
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
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}
