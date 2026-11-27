import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/complaint.dart';
import '../models/enums.dart';
import 'supabase_service.dart';

abstract class ComplaintRepository {
  Future<List<Complaint>> list();
  Future<List<ComplaintEvent>> eventsFor(String complaintId);
  Future<Complaint> save(Complaint complaint);
  Future<Complaint> markAppealed(String id, String appealEn, String appealLocal);
}

final memoryRepositoryProvider = Provider<MemoryComplaintRepository>((ref) {
  return MemoryComplaintRepository();
});

final complaintRepositoryProvider = Provider<ComplaintRepository>((ref) {
  final memory = ref.watch(memoryRepositoryProvider);
  if (!ref.watch(supabaseReadyProvider)) return memory;
  return ResilientComplaintRepository(
    local: memory,
    remote: SupabaseComplaintRepository(Supabase.instance.client),
  );
});

class MemoryComplaintRepository implements ComplaintRepository {
  MemoryComplaintRepository() : _items = sampleComplaints();

  final List<Complaint> _items;
  final Map<String, List<ComplaintEvent>> _events = {};

  @override
  Future<List<Complaint>> list() async => List.unmodifiable(_items);

  @override
  Future<List<ComplaintEvent>> eventsFor(String complaintId) async {
    return List.unmodifiable(_events[complaintId] ?? _seedEvents(complaintId));
  }

  @override
  Future<Complaint> save(Complaint complaint) async {
    _items.insert(0, complaint);
    _events[complaint.id] = [
      ComplaintEvent(
        id: 'evt-${complaint.id}',
        complaintId: complaint.id,
        type: 'status_change',
        status: ComplaintStatus.filed,
        body: 'शिकायत दर्ज हुई',
        bodyEn: 'Complaint filed',
        createdAt: complaint.createdAt,
      ),
    ];
    return complaint;
  }

  @override
  Future<Complaint> markAppealed(String id, String appealEn, String appealLocal) async {
    final index = _items.indexWhere((c) => c.id == id);
    if (index < 0) throw StateError('complaint $id');
    final updated = _items[index].copyWith(
      status: ComplaintStatus.appealed,
      appealEn: appealEn,
      appealLocal: appealLocal,
    );
    _items[index] = updated;
    final events = List<ComplaintEvent>.from(_events[id] ?? _seedEvents(id));
    events.add(ComplaintEvent(
      id: 'appeal-$id',
      complaintId: id,
      type: 'appeal',
      status: ComplaintStatus.appealed,
      body: appealLocal,
      bodyEn: appealEn,
      createdAt: DateTime.now(),
    ));
    _events[id] = events;
    return updated;
  }

  List<ComplaintEvent> _seedEvents(String id) {
    final complaint = _items.where((c) => c.id == id).firstOrNull;
    if (complaint == null) return const [];
    return [
      ComplaintEvent(
        id: 'seed-$id',
        complaintId: id,
        type: 'status_change',
        status: ComplaintStatus.filed,
        body: 'शिकायत दर्ज हुई',
        bodyEn: 'Complaint filed',
        createdAt: complaint.createdAt,
      ),
      if (complaint.status == ComplaintStatus.inProgress)
        ComplaintEvent(
          id: 'seed-progress-$id',
          complaintId: id,
          type: 'status_change',
          status: ComplaintStatus.inProgress,
          body: 'इंजीनियर को भेजा गया',
          bodyEn: 'Sent to the engineer',
          createdAt: complaint.createdAt.add(const Duration(days: 2)),
        ),
    ];
  }
}

/// Device copy is the source of truth for the UI (golden rule 7: demo never breaks);
/// remote writes go through a FIFO queue that retries in order until they land.
class ResilientComplaintRepository implements ComplaintRepository {
  ResilientComplaintRepository({required this.local, required this.remote});

  final MemoryComplaintRepository local;
  final ComplaintRepository remote;

  // FIFO so an appeal never reaches the server before the complaint it refers to.
  // Every op is idempotent server-side (upsert, record_appeal), so retrying is safe.
  // shortcut: queue lives in memory like `local`; persist both when offline-across-restarts matters.
  final _pending = Queue<Future<void> Function()>();
  Future<void>? _draining;

  /// Remote writes not yet confirmed.
  int get pendingSync => _pending.length;

  @override
  Future<List<Complaint>> list() {
    unawaited(flush());
    return local.list();
  }

  @override
  Future<List<ComplaintEvent>> eventsFor(String complaintId) => local.eventsFor(complaintId);

  @override
  Future<Complaint> save(Complaint complaint) async {
    final saved = await local.save(complaint);
    _pending.add(() => remote.save(complaint));
    await flush();
    return saved;
  }

  @override
  Future<Complaint> markAppealed(String id, String appealEn, String appealLocal) async {
    final saved = await local.markAppealed(id, appealEn, appealLocal);
    // Seeded demo complaints exist only on the device.
    if (!saved.isSample) _pending.add(() => remote.markAppealed(id, appealEn, appealLocal));
    await flush();
    return saved;
  }

  /// Sends queued writes in order; stops at the first network failure and keeps the rest.
  Future<void> flush() => _draining ??= _drain().whenComplete(() => _draining = null);

  Future<void> _drain() async {
    while (_pending.isNotEmpty) {
      try {
        await _pending.first();
        _pending.removeFirst();
      } catch (e) {
        if (e is PostgrestException && _permanent(e.code)) {
          // Bad data / constraint / RLS: retrying can never succeed, and it would block the queue.
          debugPrint('complaint sync dropped: ${e.code}');
          _pending.removeFirst();
          continue;
        }
        debugPrint('complaint sync deferred (${_pending.length} pending): ${e.runtimeType}');
        return;
      }
    }
  }

  /// SQLSTATE classes 22 (data), 23 (integrity), 42 (permission/RLS/schema) never succeed on retry.
  static bool _permanent(String? code) =>
      code != null && (code.startsWith('22') || code.startsWith('23') || code.startsWith('42'));
}

class SupabaseComplaintRepository implements ComplaintRepository {
  SupabaseComplaintRepository(this.client);

  final SupabaseClient client;

  String get _userId {
    final id = client.auth.currentUser?.id;
    if (id == null) throw StateError('anonymous session missing');
    return id;
  }

  @override
  Future<List<Complaint>> list() async {
    final rows = await client.from('complaints').select().order('created_at');
    return (rows as List<dynamic>)
        .map((row) => Complaint.fromRow(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ComplaintEvent>> eventsFor(String complaintId) async {
    final rows = await client
        .from('complaint_events')
        .select()
        .eq('complaint_id', complaintId)
        .order('created_at');
    return (rows as List<dynamic>)
        .map((row) => ComplaintEvent.fromRow(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Complaint> save(Complaint complaint) async {
    // One idempotent request: a retry after a lost response is a no-op, and the
    // "filed" event is written by a DB trigger in the same transaction.
    await client
        .from('complaints')
        .upsert(complaint.toRow(_userId), onConflict: 'id', ignoreDuplicates: true);
    return complaint;
  }

  @override
  Future<Complaint> markAppealed(String id, String appealEn, String appealLocal) async {
    // Atomic + idempotent: status change and appeal event happen together, at most once.
    await client.rpc('record_appeal', params: {'p_complaint_id': id, 'p_body': appealEn});
    final row = await client.from('complaints').select().eq('id', id).single();
    return Complaint.fromRow(row);
  }
}

List<Complaint> sampleComplaints({DateTime? now}) {
  final clock = now ?? DateTime.now();
  final rationAt = clock.subtract(const Duration(days: 20));
  final lightAt = clock.subtract(const Duration(days: 8));
  return [
    Complaint(
      id: 'sample-water',
      referenceId: _ref(clock, '0042'),
      rawTranscript: 'गली में पानी नहीं आ रहा',
      language: 'hi',
      category: 'water_supply',
      subIssue: 'पानी नहीं आ रहा',
      subIssueEn: 'No water supply',
      locationText: 'Rohini Sector 7',
      sinceWhen: '3 दिन',
      urgency: UrgencyLevel.medium,
      department: 'दिल्ली जल बोर्ड',
      departmentEn: 'Delhi Jal Board',
      portal: 'municipal',
      portalUrl: 'https://djb.gov.in/',
      portalName: 'DJB',
      formalComplaintEn:
          'Subject: No water supply in Rohini Sector 7 for 3 days.\n\nThe complainant said water has not arrived.',
      formalComplaintLocal:
          'विषय: Rohini Sector 7 में 3 दिन से पानी नहीं आ रहा।\n\nशिकायतकर्ता ने बताया कि पानी नहीं आ रहा।',
      status: ComplaintStatus.filed,
      createdAt: clock,
      dueAt: clock.add(const Duration(days: 21)),
      isSample: true,
    ),
    Complaint(
      id: 'sample-light',
      referenceId: _ref(lightAt, '0031'),
      rawTranscript: 'स्ट्रीटलाइट खराब है',
      language: 'hi',
      category: 'streetlights',
      subIssue: 'स्ट्रीटलाइट खराब',
      subIssueEn: 'Streetlight not working',
      locationText: null,
      sinceWhen: '8 दिन',
      urgency: UrgencyLevel.medium,
      department: 'स्ट्रीटलाइट विभाग',
      departmentEn: 'Municipal street lighting',
      portal: 'municipal',
      portalUrl: 'https://pgportal.gov.in/',
      portalName: 'MCD',
      formalComplaintEn: 'Subject: Streetlight not working for 8 days.',
      formalComplaintLocal: 'विषय: 8 दिन से स्ट्रीटलाइट खराब है।',
      status: ComplaintStatus.inProgress,
      createdAt: lightAt,
      dueAt: lightAt.add(const Duration(days: 21)),
      isSample: true,
    ),
    Complaint(
      id: 'sample-ration',
      referenceId: _ref(rationAt, '0017'),
      rawTranscript: 'राशन कार्ड अटका है',
      language: 'hi',
      category: 'ration',
      subIssue: 'राशन कार्ड अटका है',
      subIssueEn: 'Ration card is stuck',
      locationText: null,
      sinceWhen: '2 महीने',
      urgency: UrgencyLevel.medium,
      department: 'खाद्य एवं आपूर्ति विभाग',
      departmentEn: 'Food and Civil Supplies',
      portal: 'state',
      portalUrl: 'https://pgportal.gov.in/',
      portalName: 'CPGRAMS',
      formalComplaintEn:
          'Subject: Ration card is stuck.\n\nThe complainant said the ration card has not been updated.',
      formalComplaintLocal: 'विषय: राशन कार्ड अटका है।',
      status: ComplaintStatus.filed,
      createdAt: rationAt,
      dueAt: rationAt.add(const Duration(days: 21)),
      isSample: true,
    ),
  ];
}

String _ref(DateTime date, String suffix) {
  final y = (date.year % 100).toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return 'SHK-$y$m$d-$suffix';
}

Complaint displayComplaint(Complaint complaint, int offsetDays, {DateTime? clock}) {
  final now = (clock ?? DateTime.now()).add(Duration(days: offsetDays));
  final pending = complaint.status == ComplaintStatus.filed ||
      complaint.status == ComplaintStatus.inProgress;
  if (pending && !complaint.dueAt.isAfter(now)) {
    return complaint.copyWith(status: ComplaintStatus.overdue);
  }
  return complaint;
}

/// UUID v4: `complaints.id` is a uuid column, so anything else makes every remote insert fail.
String newLocalId() {
  final rng = Random.secure();
  final b = List<int>.generate(16, (_) => rng.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40; // version 4
  b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}
