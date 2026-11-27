enum ComplaintStatus {
  draft,
  filed,
  inProgress,
  overdue,
  appealed,
  resolved,
  closed;

  static ComplaintStatus parse(String? raw) {
    switch (raw) {
      case 'draft':
        return ComplaintStatus.draft;
      case 'filed':
        return ComplaintStatus.filed;
      case 'in_progress':
        return ComplaintStatus.inProgress;
      case 'overdue':
        return ComplaintStatus.overdue;
      case 'appealed':
        return ComplaintStatus.appealed;
      case 'resolved':
        return ComplaintStatus.resolved;
      case 'closed':
        return ComplaintStatus.closed;
      default:
        throw FormatException('complaint status: $raw');
    }
  }

  String get wire => switch (this) {
        ComplaintStatus.draft => 'draft',
        ComplaintStatus.filed => 'filed',
        ComplaintStatus.inProgress => 'in_progress',
        ComplaintStatus.overdue => 'overdue',
        ComplaintStatus.appealed => 'appealed',
        ComplaintStatus.resolved => 'resolved',
        ComplaintStatus.closed => 'closed',
      };

  bool get isOpen =>
      this != ComplaintStatus.resolved && this != ComplaintStatus.closed;
}

enum UrgencyLevel {
  low,
  medium,
  high,
  emergency;

  static UrgencyLevel parse(String? raw) {
    for (final value in UrgencyLevel.values) {
      if (value.name == raw) return value;
    }
    throw FormatException('urgency: $raw');
  }
}

enum ListenPurpose { complaint, followUp, confirm, appeal, status }

/// Complaint-flow steps shared by the UI and the controller.
enum ComplaintFlowStep {
  idle,
  recording,
  transcribing,
  analyzing,
  followUp,
  summary,
  saving,
  success,
  emergency,
  error,
}
