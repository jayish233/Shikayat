import 'package:flutter/material.dart';

import '../theme/sh_theme.dart';

/// Speech-bubble mark and the Bolseva name. Long-press opens the hidden demo.
class ShLogo extends StatelessWidget {
  const ShLogo({super.key, this.height = 56, this.onLongPress});

  final double height;
  final VoidCallback? onLongPress;

  static const asset = 'assets/branding/shikayat-mark.png';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Bolseva',
      button: onLongPress != null,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              asset,
              height: height,
              width: height,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Text('Bolseva', style: ShText.h2.copyWith(color: ShColors.primary, height: 1)),
          ],
        ),
      ),
    );
  }
}
