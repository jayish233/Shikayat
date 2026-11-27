import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/speak_bar.dart';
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
    ref.watch(demoClockProvider);
    return FutureBuilder(
      future: ref.read(complaintRepositoryProvider).list(),
      builder: (context, snapshot) {
        final items = visibleComplaints(snapshot.data ?? const [], ref.watch(demoClockProvider), ComplaintFilter.open);
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onLongPress: () => context.go('/demo'),
                        child: Text(l10n.appTitle, style: ShText.h2.copyWith(color: ShColors.primary)),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: ShColors.muted, borderRadius: BorderRadius.circular(99)),
                        child: Text(locale.toUpperCase(), style: ShText.label),
                      ),
                    ],
                  ),
                  SpeakBar(text: l10n.greeting, locale: locale),
                  const Spacer(),
                  Text(l10n.homeTitle, style: ShText.display, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(l10n.homeSubtitle, style: ShText.body.copyWith(color: ShColors.mutedForeground), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  MicButton(
                    visual: MicVisual.idle,
                    label: l10n.homeTitle,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ref.read(complaintFlowProvider.notifier).startComplaint();
                    },
                  ),
                  Text(l10n.exampleHint, style: ShText.body.copyWith(color: ShColors.mutedForeground), textAlign: TextAlign.center),
                  const Spacer(),
                  ShButton(
                    label: '${l10n.myComplaints}  ${items.length}',
                    variant: ShButtonVariant.outline,
                    onPressed: () => context.go('/complaints'),
                  ),
                  TextButton(
                    onPressed: () => context.go('/emergency'),
                    style: TextButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    child: Text(l10n.emergencyShortcut, style: ShText.label.copyWith(color: ShColors.destructive, fontSize: 18)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
