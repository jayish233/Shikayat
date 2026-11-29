import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shikayat/models/complaint.dart';
import 'package:shikayat/models/enums.dart';
import 'package:shikayat/models/routing_rule.dart';
import 'package:shikayat/services/appeal_draft.dart';
import 'package:shikayat/services/complaint_repository.dart';
import 'package:shikayat/services/local_analyzer.dart';
import 'package:shikayat/services/voice_intent.dart';

void main() {
  late RoutingTable routing;
  late LocalComplaintAnalyzer analyzer;

  setUpAll(() {
    routing = RoutingTable.parse(File('assets/config/routing.json').readAsStringSync());
    analyzer = LocalComplaintAnalyzer(routing);
  });

  test('routing table has the 11 civic categories', () {
    expect(routing.rules, hasLength(11));
  });

  test('demo utterance asks one follow-up and routes Rohini water to Jal Board', () {
    final result = analyzer.analyze(
      transcript: 'Hamari gali mein teen din se paani nahi aa raha, Rohini sector 7.',
      language: 'hi',
    );
    expect(result.urgency, isNot(UrgencyLevel.emergency));
    expect(result.category, 'water_supply');
    expect(result.locationText, 'Rohini sector 7');
    expect(result.sinceWhen, '3 दिन');
    expect(result.department, 'दिल्ली जल बोर्ड');
    expect(result.missingFields, ['scope']);
    expect(result.followUpQuestionLocal, contains('गली'));
    expect(result.formalComplaintEn.toLowerCase(), contains('rohini sector 7'));
  });

  test('a second answer clears the follow-up without inventing a place', () {
    final result = analyzer.analyze(
      transcript: 'Hamari gali mein teen din se paani nahi aa raha, Rohini sector 7.',
      language: 'hi',
      answers: const ['पूरी गली'],
    );
    expect(result.missingFields, isEmpty);
    expect(result.followUpQuestionLocal, isNull);
    expect(result.formalComplaintLocal, contains('पूरी गली'));
    expect(result.spokenSummaryLocal, contains('दिल्ली जल बोर्ड'));
  });

  test('missing location is asked and not invented', () {
    final result = analyzer.analyze(transcript: 'paani nahi aa raha', language: 'hi');
    expect(result.locationText, isNull);
    expect(result.missingFields, contains('location_text'));
    expect(result.formalComplaintEn.toLowerCase(), isNot(contains('rohini')));
    expect(result.department, isNot('दिल्ली जल बोर्ड'));
  });

  test('emergencies are not grievances', () {
    final result = analyzer.analyze(transcript: 'gali mein aag lagi hai', language: 'hi');
    expect(result.urgency, UrgencyLevel.emergency);
    expect(result.formalComplaintEn, isEmpty);
    expect(result.isEmergency, isTrue);
  });

  test('voice confirm accepts haan and nahi', () {
    expect(parseConfirm('हाँ, भेजो'), ConfirmIntent.yes);
    expect(parseConfirm('haan'), ConfirmIntent.yes);
    expect(parseConfirm('yes'), ConfirmIntent.yes);
    expect(parseConfirm('theek hai'), ConfirmIntent.yes);
    expect(parseConfirm('नहीं'), ConfirmIntent.no);
    expect(parseConfirm('nahi'), ConfirmIntent.no);
    expect(isSkipPhrase('पता नहीं'), isTrue);
  });

  test('reference ids match BLS-YYMMDD-XXXX', () {
    final id = newReferenceId(DateTime(2026, 11, 27, 12));
    expect(referenceIdPattern.hasMatch(id), isTrue);
    expect(id, startsWith('BLS-261127-'));
  });

  test('appeal cites the original reference, date and department', () {
    final clock = DateTime(2026, 11, 27);
    final samples = sampleComplaints(now: clock);
    final ration = samples.firstWhere((item) => item.category == 'ration');
    final shown = displayComplaint(ration, 21, clock: clock);
    expect(shown.status, ComplaintStatus.overdue);
    final draft = AppealDraft.fromComplaint(ration);
    expect(draft.english, contains(ration.referenceId));
    expect(draft.english, contains(ration.departmentEn));
    expect(draft.english, contains('21 days'));
    expect(draft.local, contains(ration.referenceId));
  });

  test('plus 21 days does not mark a brand new complaint overdue before the sla', () {
    final clock = DateTime(2026, 11, 27, 9);
    final water = sampleComplaints(now: clock).firstWhere((item) => item.id == 'sample-water');
    expect(displayComplaint(water, 0, clock: clock).status, ComplaintStatus.filed);
    expect(displayComplaint(water, 21, clock: clock).status, ComplaintStatus.overdue);
  });
}
