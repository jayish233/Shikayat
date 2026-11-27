import 'dart:convert';

class LocationHint {
  const LocationHint({
    required this.match,
    required this.department,
    required this.departmentLocal,
    required this.portal,
    required this.portalUrl,
    required this.portalName,
  });

  final List<String> match;
  final String department;
  final Map<String, String> departmentLocal;
  final String portal;
  final String portalUrl;
  final String portalName;

  factory LocationHint.fromJson(Map<String, dynamic> json) {
    return LocationHint(
      match: (json['match'] as List<dynamic>).map((e) => e.toString()).toList(),
      department: json['department'] as String,
      departmentLocal: _local(json['department_local']),
      portal: json['portal'] as String,
      portalUrl: json['portal_url'] as String,
      portalName: json['portal_name'] as String,
    );
  }
}

class RoutingRule {
  const RoutingRule({
    required this.category,
    required this.department,
    required this.departmentLocal,
    required this.portal,
    required this.portalUrl,
    required this.portalName,
    required this.slaDays,
    required this.hints,
  });

  final String category;
  final String department;
  final Map<String, String> departmentLocal;
  final String portal;
  final String portalUrl;
  final String portalName;
  final int slaDays;
  final List<LocationHint> hints;

  factory RoutingRule.fromJson(Map<String, dynamic> json) {
    final hints = (json['hints'] as List<dynamic>? ?? [])
        .map((e) => LocationHint.fromJson(e as Map<String, dynamic>))
        .toList();
    return RoutingRule(
      category: json['category'] as String,
      department: json['department'] as String,
      departmentLocal: _local(json['department_local']),
      portal: json['portal'] as String,
      portalUrl: json['portal_url'] as String,
      portalName: json['portal_name'] as String,
      slaDays: json['sla_days'] as int? ?? 21,
      hints: hints,
    );
  }
}

class ResolvedRoute {
  const ResolvedRoute({
    required this.departmentEn,
    required this.departmentLocal,
    required this.portal,
    required this.portalUrl,
    required this.portalName,
    required this.slaDays,
  });

  final String departmentEn;
  final Map<String, String> departmentLocal;
  final String portal;
  final String portalUrl;
  final String portalName;
  final int slaDays;

  String departmentFor(String language) =>
      departmentLocal[language] ?? departmentLocal['en'] ?? departmentEn;
}

class RoutingTable {
  const RoutingTable(this.rules);

  final List<RoutingRule> rules;

  factory RoutingTable.parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final list = (json['rules'] as List<dynamic>)
        .map((e) => RoutingRule.fromJson(e as Map<String, dynamic>))
        .toList();
    if (list.length < 11) {
      throw FormatException('routing rules: ${list.length}');
    }
    return RoutingTable(list);
  }

  ResolvedRoute resolve(String category, String? location) {
    final rule = rules.firstWhere(
      (r) => r.category == category,
      orElse: () => rules.firstWhere((r) => r.category == 'other'),
    );
    final haystack = (location ?? '').toLowerCase();
    for (final hint in rule.hints) {
      final hit = hint.match.any((token) => haystack.contains(token.toLowerCase()));
      if (hit) {
        return ResolvedRoute(
          departmentEn: hint.department,
          departmentLocal: hint.departmentLocal,
          portal: hint.portal,
          portalUrl: hint.portalUrl,
          portalName: hint.portalName,
          slaDays: rule.slaDays,
        );
      }
    }
    return ResolvedRoute(
      departmentEn: rule.department,
      departmentLocal: rule.departmentLocal,
      portal: rule.portal,
      portalUrl: rule.portalUrl,
      portalName: rule.portalName,
      slaDays: rule.slaDays,
    );
  }
}

Map<String, String> _local(Object? raw) {
  final map = raw as Map<String, dynamic>? ?? {};
  return map.map((key, value) => MapEntry(key, value.toString()));
}
