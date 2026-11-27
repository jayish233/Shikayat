import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../services/tts_service.dart';
import '../l10n/app_localizations.dart';
import '../theme/sh_theme.dart';

class SpeakBar extends ConsumerStatefulWidget {
  const SpeakBar({super.key, required this.text, required this.locale, this.autoplay = true});

  final String text;
  final String locale;
  final bool autoplay;

  @override
  ConsumerState<SpeakBar> createState() => _SpeakBarState();
}

class _SpeakBarState extends ConsumerState<SpeakBar> {
  @override
  void initState() {
    super.initState();
    if (widget.autoplay) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
    }
  }

  @override
  void didUpdateWidget(SpeakBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoplay && oldWidget.text != widget.text) {
      _speak();
    }
  }

  Future<void> _speak() => ref.read(ttsServiceProvider).speak(widget.text, widget.locale);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: l10n.replay,
          child: IconButton(
            onPressed: _speak,
            icon: const Icon(LucideIcons.volume2, size: 28),
            color: ShColors.primary,
            style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Padding(padding: const EdgeInsets.only(top: 12), child: Text(widget.text, style: ShText.body))),
      ],
    );
  }
}
