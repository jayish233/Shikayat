// Regression tests for the bugs listed in BUGS.md.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shikayat/features/onboarding/controller/settings_controller.dart';
import 'package:shikayat/models/complaint.dart';
import 'package:shikayat/models/enums.dart';
import 'package:shikayat/models/routing_rule.dart';
import 'package:shikayat/services/complaint_repository.dart';
import 'package:shikayat/services/local_analyzer.dart';
import 'package:shikayat/services/voice_intent.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late LocalComplaintAnalyzer analyzer;
  setUpAll(() {
    analyzer = LocalComplaintAnalyzer(
      RoutingTable.parse(File('assets/config/routing.json').readAsStringSync()),
    );
  });
  analyze(String text, [String lang = 'hi']) => analyzer.analyze(transcript: text, language: lang);

  group('#1 stored language', () {
    test('an unsupported stored code re-asks instead of silently using Hindi', () async {
      SharedPreferences.setMockInitialValues({'locale': 'xx', 'languageChosen': true});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final settings = await container.read(settingsProvider.future);
      expect(settings.locale, 'hi');
      expect(settings.languageChosen, isFalse);
    });

    test('a supported stored code is kept', () async {
      SharedPreferences.setMockInitialValues({'locale': 'ta', 'languageChosen': true});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final settings = await container.read(settingsProvider.future);
      expect(settings.locale, 'ta');
      expect(settings.languageChosen, isTrue);
    });
  });

  group('#2 whole-word matching', () {
    test('"aage"/"आगे" (ahead) is not "aag"/"आग" (fire)', () {
      expect(analyze('gali ke aage streetlight kharab hai').urgency, isNot(UrgencyLevel.emergency));
      expect(analyze('घर के आगे स्ट्रीटलाइट खराब है').category, 'streetlights');
      expect(analyze('aag lagi hai').urgency, UrgencyLevel.emergency);
      expect(analyze('मकान में आग लगी है').urgency, UrgencyLevel.emergency);
    });

    test('"jaldi" is not water ("jal"), plurals and Indic inflections still match', () {
      expect(analyze('jaldi kijiye, sadak mein gaddha hai').category, 'roads');
      expect(analyze('the streetlights are broken', 'en').category, 'streetlights');
      expect(analyze('Delhi Jal Board ka paani').category, 'water_supply');
      expect(analyze('தண்ணீர் வரவில்லை', 'ta').subIssueEn, 'No water supply');
    });
  });

  group('#4 since-when never invents a number', () {
    test('"fifteen days" is not "3 days", "anek din" is not "1 day"', () {
      expect(analyze('fifteen days se paani nahi', 'en').sinceWhen, isNull);
      expect(analyze('anek din se paani nahi').sinceWhen, isNull);
    });

    test('Hindi long-ī months, weeks, Marathi units', () {
      expect(analyze('2 महीने से राशन नहीं मिला').sinceWhen, '2 महीने');
      expect(analyze('do hafte se kachra pada hai').sinceWhen, '2 हफ्ते');
      expect(analyze('3 दिवस पाणी नाही', 'mr').sinceWhen, '3 दिवस');
      expect(analyze('no water for 2 weeks', 'en').sinceWhen, '2 weeks');
      expect(analyze('teen din se paani nahi').sinceWhen, '3 दिन');
    });
  });

  group('#5 voice intents', () {
    test('skip phrase must be whole words', () {
      expect(isSkipPhrase('pata nahi'), isTrue);
      expect(isSkipPhrase("I don't know"), isTrue);
      expect(isSkipPhrase('আমি জানি নামটা'), isFalse); // "I know the name" contains "জানি না"
    });

    test('confirm words are whole words; Tamil stem still matches', () {
      expect(parseConfirm('नहीं होगा'), ConfirmIntent.no); // "हो" inside "होगा" is not "yes"
      expect(parseConfirm('சரிதான்'), ConfirmIntent.yes);
      expect(parseConfirm('nahi'), ConfirmIntent.no);
    });
  });

  group('#3 remote sync is queued, ordered and retried', () {
    late _FlakyRemote remote;
    late ResilientComplaintRepository repo;
    setUp(() {
      remote = _FlakyRemote();
      repo = ResilientComplaintRepository(local: MemoryComplaintRepository(), remote: remote);
    });

    test('a network failure keeps the write and retries it in order', () async {
      final c = _complaint();
      remote.failNext = 1;
      await repo.save(c);
      expect(repo.pendingSync, 1);
      await repo.markAppealed(c.id, 'appeal', 'अपील');
      expect(remote.calls, ['save ${c.id}', 'appeal ${c.id}']);
      expect(repo.pendingSync, 0);
    });

    test('a permanent server rejection is dropped so it cannot block the queue', () async {
      remote.reject = true;
      await repo.save(_complaint());
      expect(repo.pendingSync, 0);
    });

    test('seeded demo complaints are never sent to the server', () async {
      final sample = (await repo.list()).firstWhere((c) => c.isSample);
      await repo.markAppealed(sample.id, 'appeal', 'अपील');
      expect(remote.calls, isEmpty);
    });
  });

  test('#3 local ids are UUID v4 (complaints.id is a uuid column)', () {
    expect(
      newLocalId(),
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );
  });
}

Complaint _complaint() {
  final now = DateTime.now();
  return Complaint(
    id: newLocalId(),
    referenceId: newReferenceId(now),
    rawTranscript: 't',
    language: 'hi',
    category: 'roads',
    subIssue: null,
    subIssueEn: null,
    locationText: null,
    sinceWhen: null,
    urgency: UrgencyLevel.medium,
    department: 'd',
    departmentEn: 'd',
    portal: 'municipal',
    portalUrl: 'https://pgportal.gov.in/',
    portalName: 'CPGRAMS',
    formalComplaintEn: 'e',
    formalComplaintLocal: 'l',
    status: ComplaintStatus.filed,
    createdAt: now,
    dueAt: now.add(const Duration(days: 21)),
  );
}

class _FlakyRemote implements ComplaintRepository {
  int failNext = 0;
  bool reject = false;
  final calls = <String>[];

  Future<void> _call(String label) async {
    if (reject) throw const PostgrestException(message: 'bad', code: '23514');
    if (failNext > 0) {
      failNext--;
      throw const SocketException('offline');
    }
    calls.add(label);
  }

  @override
  Future<Complaint> save(Complaint complaint) async {
    await _call('save ${complaint.id}');
    return complaint;
  }

  @override
  Future<Complaint> markAppealed(String id, String appealEn, String appealLocal) async {
    await _call('appeal $id');
    return _complaint();
  }

  @override
  Future<List<Complaint>> list() async => [];

  @override
  Future<List<ComplaintEvent>> eventsFor(String complaintId) async => [];
}
