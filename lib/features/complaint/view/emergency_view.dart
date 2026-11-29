import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/actions.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_toast.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../complaint/controller/complaint_flow_controller.dart';
import '../../onboarding/controller/settings_controller.dart';

class EmergencyView extends ConsumerWidget {
  const EmergencyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    Future<void> dial(String number) async {
      final opened = await openExternal(Uri.parse('tel:$number'));
      if (!opened && context.mounted) showShToast(context, l10n.pleaseRepeat, error: true);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.securityCheck, style: ShText.label.copyWith(color: ShColors.destructiveDeep)),
              const SizedBox(height: 8),
              Text(l10n.emergencyTitle, style: ShText.display),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: ShColors.destructiveSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ShColors.destructiveDeep),
                ),
                child: SpeakBar(text: l10n.emergencyBody, locale: locale),
              ),
              const Spacer(),
              ShButton(label: l10n.call112, variant: ShButtonVariant.destructive, onPressed: () => dial('112')),
              const SizedBox(height: 12),
              ShButton(label: l10n.fire101, variant: ShButtonVariant.outline, onPressed: () => dial('101')),
              const SizedBox(height: 12),
              ShButton(label: l10n.ambulance108, variant: ShButtonVariant.outline, onPressed: () => dial('108')),
              const SizedBox(height: 12),
              ShButton(label: l10n.women1091, variant: ShButtonVariant.outline, onPressed: () => dial('1091')),
              const SizedBox(height: 12),
              ShButton(
                label: l10n.notEmergency,
                variant: ShButtonVariant.outline,
                onPressed: () async {
                  await ref.read(complaintFlowProvider.notifier).reset();
                  if (context.mounted) context.go('/');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
