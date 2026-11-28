import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// True under `flutter test`. Checked through kIsWeb first because
/// `Platform.environment` throws on web, which would crash the first frame.
final bool isFlutterTest = !kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true';
