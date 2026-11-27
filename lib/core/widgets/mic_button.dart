import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/sh_theme.dart';

enum MicVisual { idle, listening, thinking, speaking, disabled }

class MicButton extends StatefulWidget {
  const MicButton({super.key, required this.visual, required this.onPressed, required this.label});

  final MicVisual visual;
  final VoidCallback? onPressed;
  final String label;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didUpdateWidget(MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  void _sync() {
    final reduce = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (widget.visual == MicVisual.listening && !reduce) {
      _pulse.repeat();
    } else {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (widget.visual) {
      MicVisual.speaking => ShColors.info,
      MicVisual.thinking => ShColors.mutedForeground,
      MicVisual.disabled => ShColors.muted,
      _ => ShColors.primary,
    };
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: SizedBox(
          width: 148,
          height: 148,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final scale = widget.visual == MicVisual.listening ? 1 + (_pulse.value * 0.08) : 1.0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.visual == MicVisual.listening)
                    Container(
                      width: 148,
                      height: 148,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ShColors.primary.withValues(alpha: 0.16),
                      ),
                    ),
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.visual == MicVisual.thinking ? ShColors.muted : color,
                      ),
                      child: widget.visual == MicVisual.thinking
                          ? const Padding(
                              padding: EdgeInsets.all(36),
                              child: CircularProgressIndicator(strokeWidth: 3, color: ShColors.primary),
                            )
                          : Icon(
                              widget.visual == MicVisual.speaking ? LucideIcons.volume2 : LucideIcons.mic,
                              color: Colors.white,
                              size: 42,
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
