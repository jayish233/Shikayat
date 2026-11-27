import 'enums.dart';

class AnalysisResult {
  const AnalysisResult({
    required this.language,
    required this.category,
    required this.subIssue,
    required this.subIssueEn,
    required this.locationText,
    required this.sinceWhen,
    required this.urgency,
    required this.missingFields,
    required this.followUpQuestionLocal,
    required this.department,
    required this.departmentEn,
    required this.portal,
    required this.portalUrl,
    required this.portalName,
    required this.formalComplaintEn,
    required this.formalComplaintLocal,
    required this.spokenSummaryLocal,
  });

  final String language;
  final String category;
  final String? subIssue;
  final String? subIssueEn;
  final String? locationText;
  final String? sinceWhen;
  final UrgencyLevel urgency;
  final List<String> missingFields;
  final String? followUpQuestionLocal;
  final String department;
  final String departmentEn;
  final String portal;
  final String portalUrl;
  final String portalName;
  final String formalComplaintEn;
  final String formalComplaintLocal;
  final String spokenSummaryLocal;

  bool get isEmergency => urgency == UrgencyLevel.emergency;

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final language = _string(json, 'language');
    final category = _string(json, 'category');
    final department = _string(json, 'department');
    final portal = _string(json, 'portal');
    if (portal != 'municipal' && portal != 'state' && portal != 'CPGRAMS') {
      throw FormatException('portal: $portal');
    }
    final missing = json['missing_fields'];
    if (missing is! List) throw const FormatException('missing_fields');
    return AnalysisResult(
      language: language,
      category: category,
      subIssue: _optional(json, 'sub_issue'),
      subIssueEn: _optional(json, 'sub_issue_en'),
      locationText: _optional(json, 'location_text'),
      sinceWhen: _optional(json, 'since_when'),
      urgency: UrgencyLevel.parse(json['urgency'] as String?),
      missingFields: missing.map((e) => e.toString()).toList(),
      followUpQuestionLocal: _optional(json, 'follow_up_question_local'),
      department: department,
      departmentEn: _optional(json, 'department_en') ?? department,
      portal: portal,
      portalUrl: _optional(json, 'portal_url') ?? 'https://pgportal.gov.in/',
      portalName: _optional(json, 'portal_name') ?? 'CPGRAMS',
      formalComplaintEn: _string(json, 'formal_complaint_en'),
      formalComplaintLocal: _string(json, 'formal_complaint_local'),
      spokenSummaryLocal: _string(json, 'spoken_summary_local'),
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language,
        'category': category,
        'sub_issue': subIssue,
        'sub_issue_en': subIssueEn,
        'location_text': locationText,
        'since_when': sinceWhen,
        'urgency': urgency.name,
        'missing_fields': missingFields,
        'follow_up_question_local': followUpQuestionLocal,
        'department': department,
        'department_en': departmentEn,
        'portal': portal,
        'portal_url': portalUrl,
        'portal_name': portalName,
        'formal_complaint_en': formalComplaintEn,
        'formal_complaint_local': formalComplaintLocal,
        'spoken_summary_local': spokenSummaryLocal,
      };

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException(key);
    }
    return value;
  }

  static String? _optional(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) throw FormatException(key);
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
