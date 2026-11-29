import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sh_logo.dart';
import '../../../core/widgets/sh_button.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../services/stt_service.dart';
import '../../../services/tts_service.dart';
import '../../../services/voice_intent.dart';
import '../controller/settings_controller.dart';

class LanguageOption {
  const LanguageOption(this.code, this.nativeName, this.englishName);
  final String code;
  final String nativeName;
  final String englishName;
}

const languages = [
  LanguageOption('hi', 'हिंदी', 'Hindi'),
  LanguageOption('en', 'English', 'English'),
  LanguageOption('ta', 'தமிழ்', 'Tamil'),
  LanguageOption('bn', 'বাংলা', 'Bengali'),
  LanguageOption('mr', 'मराठी', 'Marathi'),
  LanguageOption('te', 'తెలుగు', 'Telugu'),
];

class LanguageView extends ConsumerStatefulWidget {
  const LanguageView({super.key});

  @override
  ConsumerState<LanguageView> createState() => _LanguageViewState();
}

class _LanguageViewState extends ConsumerState<LanguageView> {
  String _selected = 'hi';
  var _listening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = ref.read(settingsProvider).value?.locale ?? 'hi';
      setState(() => _selected = locale);
      ref.read(ttsServiceProvider).speak('अपनी भाषा चुनिए', locale);
    });
  }

  Future<void> _pick(LanguageOption option) async {
    setState(() => _selected = option.code);
    await ref.read(settingsProvider.notifier).preview(option.code);
    await ref.read(ttsServiceProvider).speak(option.nativeName, option.code);
  }

  Future<void> _listen() async {
    HapticFeedback.mediumImpact();
    setState(() => _listening = true);
    final started = await ref.read(sttServiceProvider).start(
      language: _selected,
      onPartial: (partial, amplitude) {},
      onFinal: (text) async {
        final code = languageFromSpeech(text);
        if (code != null) {
          final option = languages.firstWhere((item) => item.code == code);
          await _pick(option);
        }
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!started && mounted) setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShLogo(onLongPress: () => context.go('/demo')),
              const SizedBox(height: 12),
              Text(l10n.chooseLanguageTitle, style: ShText.display),
              const SizedBox(height: 8),
              Text(l10n.chooseLanguageHint, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.7,
                children: [
                  for (final option in languages)
                    ShCard(
                      color: _selected == option.code ? ShColors.primarySoft : Colors.white,
                      borderColor: _selected == option.code ? ShColors.primary : ShColors.border,
                      onTap: () => _pick(option),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(option.nativeName, style: shScriptTitle(option.code)),
                          Text(option.englishName, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.orJustSay, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
              const SizedBox(height: 12),
              Center(
                child: MicButton(
                  visual: _listening ? MicVisual.listening : MicVisual.idle,
                  label: l10n.chooseLanguageHint,
                  onPressed: _listen,
                ),
              ),
              ShButton(
                label: l10n.continueLabel,
                onPressed: () async {
                  await ref.read(settingsProvider.notifier).confirmLanguage(_selected);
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
