import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/routing_rule.dart';

final routingTableProvider = FutureProvider<RoutingTable>((ref) async {
  try {
    final raw = await rootBundle.loadString('assets/config/routing.json');
    return RoutingTable.parse(raw);
  } catch (_) {
    return RoutingTable.parse(await rootBundle.loadString('assets/config/routing.json'));
  }
});
