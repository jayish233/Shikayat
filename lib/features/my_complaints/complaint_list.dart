import '../../models/complaint.dart';
import '../../models/enums.dart';
import '../../services/complaint_repository.dart';

enum ComplaintFilter { all, open, resolved }

List<Complaint> visibleComplaints(List<Complaint> items, int offsetDays, ComplaintFilter filter) {
  final shown = items.map((item) => displayComplaint(item, offsetDays)).toList();
  shown.sort((a, b) {
    final aOver = a.status == ComplaintStatus.overdue;
    final bOver = b.status == ComplaintStatus.overdue;
    if (aOver != bOver) return aOver ? -1 : 1;
    if (aOver && bOver) return a.createdAt.compareTo(b.createdAt);
    return b.createdAt.compareTo(a.createdAt);
  });
  return shown.where((item) {
    return switch (filter) {
      ComplaintFilter.all => true,
      ComplaintFilter.open => item.status.isOpen,
      ComplaintFilter.resolved => !item.status.isOpen,
    };
  }).toList();
}

Complaint? matchComplaint(List<Complaint> items, String transcript) {
  if (items.isEmpty) return null;
  final text = transcript.toLowerCase();
  for (final item in items) {
    final words = [item.category, item.subIssue ?? '', item.subIssueEn ?? ''].join(' ').toLowerCase();
    if (words.split(RegExp(r'\s+')).any((word) => word.length > 3 && text.contains(word))) {
      return item;
    }
  }
  return items.first;
}
