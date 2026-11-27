import 'package:intl/intl.dart';

import '../models/complaint.dart';

class AppealDraft {
  const AppealDraft({required this.english, required this.local});

  final String english;
  final String local;

  static AppealDraft fromComplaint(Complaint complaint) {
    final filed = DateFormat('d MMM y').format(complaint.createdAt);
    final subject = complaint.subIssueEn ?? complaint.subIssue ?? complaint.category;
    final english = 'Appeal: grievance ${complaint.referenceId} '
        '($subject, filed $filed) has had no response for 21 days. '
        'The complaint was addressed to ${complaint.departmentEn}. '
        'Kindly expedite action on the original facts:\n${complaint.formalComplaintEn}';
    final localSubject = complaint.subIssue ?? complaint.subIssueEn ?? complaint.category;
    final local = 'अपील: शिकायत ${complaint.referenceId} '
        '($localSubject, दर्ज $filed) पर 21 दिन से कोई जवाब नहीं है। '
        'यह ${complaint.department} को भेजी गई थी। '
        'मूल बातों पर कार्रवाई करें:\n${complaint.formalComplaintLocal}';
    return AppealDraft(english: english, local: local);
  }
}
