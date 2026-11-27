import 'package:flutter/material.dart';

import '../theme/sh_theme.dart';

void showShToast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: error ? ShColors.destructive : ShColors.foreground,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Text(message, style: ShText.body.copyWith(color: Colors.white)),
    ),
  );
}
