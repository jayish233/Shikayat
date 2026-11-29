import 'enums.dart';

class Complaint {
  const Complaint({
    required this.id,
    required this.referenceId,
    required this.rawTranscript,
    required this.language,
    required this.category,
    required this.subIssue,
    required this.subIssueEn,
    required this.locationText,
    required this.sinceWhen,
    required this.urgency,
    required this.department,
    required this.departmentEn,
    required this.portal,
    required this.portalUrl,
    required this.portalName,
    required this.formalComplaintEn,
    required this.formalComplaintLocal,
    required this.status,
    required this.createdAt,
    required this.dueAt,
    this.lat,
    this.lng,
    this.photoUrl,
    this.appealEn,
    this.appealLocal,
    this.isSample = false,
  });

  final String id;
  final String referenceId;
  final String rawTranscript;
  final String language;
  final String category;
  final String? subIssue;
  final String? subIssueEn;
  final String? locationText;
  final String? sinceWhen;
  final UrgencyLevel urgency;
  final String department;
  final String departmentEn;
  final String portal;
  final String? portalUrl;
  final String portalName;
  final String formalComplaintEn;
  final String formalComplaintLocal;
  final String? photoUrl;
  final double? lat;
  final double? lng;
  final ComplaintStatus status;
  final DateTime createdAt;
  final DateTime dueAt;
  final String? appealEn;
  final String? appealLocal;
  final bool isSample;

  String titleFor(String locale) =>
      locale == 'en' ? (subIssueEn ?? subIssue ?? category) : (subIssue ?? subIssueEn ?? category);

  String departmentFor(String locale) =>
      locale == 'en' ? departmentEn : department;

  String appealFor(String locale) =>
      locale == 'en' ? (appealEn ?? appealLocal ?? '') : (appealLocal ?? appealEn ?? '');

  /// Only status and the appeal text change after filing; every other field is
  /// the filed record and is deliberately immutable, so it is always carried over.
  Complaint copyWith({
    ComplaintStatus? status,
    String? appealEn,
    String? appealLocal,
  }) {
    return Complaint(
      id: id,
      referenceId: referenceId,
      rawTranscript: rawTranscript,
      language: language,
      category: category,
      subIssue: subIssue,
      subIssueEn: subIssueEn,
      locationText: locationText,
      sinceWhen: sinceWhen,
      urgency: urgency,
      department: department,
      departmentEn: departmentEn,
      portal: portal,
      portalUrl: portalUrl,
      portalName: portalName,
      formalComplaintEn: formalComplaintEn,
      formalComplaintLocal: formalComplaintLocal,
      photoUrl: photoUrl,
      lat: lat,
      lng: lng,
      status: status ?? this.status,
      createdAt: createdAt,
      dueAt: dueAt,
      appealEn: appealEn ?? this.appealEn,
      appealLocal: appealLocal ?? this.appealLocal,
      isSample: isSample,
    );
  }

  Map<String, dynamic> toRow(String userId) => {
        'id': id,
        'user_id': userId,
        'reference_id': referenceId,
        'raw_transcript': rawTranscript,
        'language': language,
        'category': category,
        'sub_issue': subIssue,
        'location_text': locationText,
        'lat': lat,
        'lng': lng,
        'since_when': sinceWhen,
        'urgency': urgency.name,
        'department': departmentEn,
        'portal': portal,
        'portal_url': portalUrl,
        'formal_complaint_en': formalComplaintEn,
        'formal_complaint_local': formalComplaintLocal,
        'photo_url': photoUrl,
        'status': status.wire,
        'created_at': createdAt.toUtc().toIso8601String(),
        'due_at': dueAt.toUtc().toIso8601String(),
      };

  factory Complaint.fromRow(Map<String, dynamic> row) {
    return Complaint(
      id: row['id'].toString(),
      referenceId: row['reference_id'] as String,
      rawTranscript: row['raw_transcript'] as String? ?? '',
      language: row['language'] as String? ?? 'hi',
      category: row['category'] as String,
      subIssue: row['sub_issue'] as String?,
      subIssueEn: row['sub_issue'] as String?,
      locationText: row['location_text'] as String?,
      sinceWhen: row['since_when'] as String?,
      urgency: UrgencyLevel.parse(row['urgency'] as String? ?? 'medium'),
      department: row['department'] as String,
      departmentEn: row['department'] as String,
      portal: row['portal'] as String,
      portalUrl: row['portal_url'] as String?,
      portalName: row['portal'] as String? ?? 'CPGRAMS',
      formalComplaintEn: row['formal_complaint_en'] as String? ?? '',
      formalComplaintLocal: row['formal_complaint_local'] as String? ?? '',
      photoUrl: row['photo_url'] as String?,
      lat: (row['lat'] as num?)?.toDouble(),
      lng: (row['lng'] as num?)?.toDouble(),
      status: ComplaintStatus.parse(row['status'] as String?),
      createdAt: DateTime.parse(row['created_at'] as String),
      dueAt: DateTime.parse(row['due_at'] as String),
    );
  }
}

class ComplaintEvent {
  const ComplaintEvent({
    required this.id,
    required this.complaintId,
    required this.type,
    required this.createdAt,
    this.status,
    this.body,
    this.bodyEn,
  });

  final String id;
  final String complaintId;
  final String type;
  final ComplaintStatus? status;
  final String? body;
  final String? bodyEn;
  final DateTime createdAt;

  String textFor(String locale) =>
      locale == 'en' ? (bodyEn ?? body ?? '') : (body ?? bodyEn ?? '');

  factory ComplaintEvent.fromRow(Map<String, dynamic> row) {
    final status = row['status'] as String?;
    return ComplaintEvent(
      id: row['id'].toString(),
      complaintId: row['complaint_id'].toString(),
      type: row['type'] as String? ?? 'note',
      status: status == null ? null : ComplaintStatus.parse(status),
      body: row['body'] as String?,
      bodyEn: row['body'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

String newReferenceId(DateTime now) {
  final y = (now.year % 100).toString().padLeft(2, '0');
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  final suffix = (now.microsecondsSinceEpoch % 0xFFFF)
      .toRadixString(16)
      .padLeft(4, '0')
      .toUpperCase();
  return 'BLS-$y$m$d-$suffix';
}

/// Reference ids look like BLS-261127-0042. Older saves still use SHK-.
final referenceIdPattern = RegExp(r'^(BLS|SHK)-\d{6}-[0-9A-F]{4}$');
