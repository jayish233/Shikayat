import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../onboarding/controller/settings_controller.dart';

class ThinkingView extends ConsumerWidget {
  const ThinkingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SpeakBar(text: l10n.thinkingTitle, locale: locale),
              const Spacer(),
              MicButton(visual: MicVisual.thinking, onPressed: null, label: l10n.thinkingTitle),
              const SizedBox(height: 24),
              const _Skeleton(),
              const SizedBox(height: 12),
              const _Skeleton(widthFactor: 0.7),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.widthFactor = 1});
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(height: 18, decoration: BoxDecoration(color: ShColors.muted, borderRadius: BorderRadius.circular(8))),
    );
  }
}
