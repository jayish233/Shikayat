import 'package:flutter/material.dart';

import '../theme/sh_theme.dart';

class Waveform extends StatefulWidget {
  const Waveform({super.key, required this.amplitude, this.live = true});

  final double amplitude;
  final bool live;

  @override
  State<Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<Waveform> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 48,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final wave = reduce || !widget.live
                  ? 0.45
                  : (0.35 + ((index.isEven ? _controller.value : 1 - _controller.value) * widget.amplitude));
              return Container(
                width: 8,
                height: 12 + 32 * wave.clamp(0.2, 1),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: ShColors.primary,
                  borderRadius: BorderRadius.circular(99),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
