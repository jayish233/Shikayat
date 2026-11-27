import 'package:flutter_riverpod/flutter_riverpod.dart';

final demoClockProvider = NotifierProvider<DemoClock, int>(DemoClock.new);

class DemoClock extends Notifier<int> {
  @override
  int build() => 0;

  void advance() => state += 21;

  void reset() => state = 0;
}
