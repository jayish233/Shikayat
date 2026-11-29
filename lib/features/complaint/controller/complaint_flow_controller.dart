import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/analysis_result.dart';
import '../../../models/complaint.dart';
import '../../../models/complaint_flow_state.dart';
import '../../../models/enums.dart';
import '../../../services/complaint_repository.dart';
import '../../../services/llm_service.dart';
import '../../../services/stt_service.dart';
import '../../../services/voice_intent.dart';
import '../../onboarding/controller/settings_controller.dart';

final complaintFlowProvider =
    NotifierProvider<ComplaintFlowController, ComplaintFlowState>(ComplaintFlowController.new);

class ComplaintFlowController extends Notifier<ComplaintFlowState> {
  var _session = 0;

  @override
  ComplaintFlowState build() => const ComplaintFlowState.idle();

  String get _locale => ref.read(settingsProvider).value?.locale ?? 'hi';

  Future<void> startComplaint() => _listen(ListenPurpose.complaint, keepAnswers: false);

  Future<void> startFollowUp() => _listen(ListenPurpose.followUp, keepAnswers: true);

  Future<void> startConfirm() => _listen(ListenPurpose.confirm, keepAnswers: true);

  Future<void> restartComplaint() async {
    await ref.read(sttServiceProvider).cancel();
    state = const ComplaintFlowState.idle();
    await startComplaint();
  }

  Future<void> _listen(ListenPurpose purpose, {required bool keepAnswers}) async {
    final session = ++_session;
    state = state.copyWith(
      step: ComplaintFlowStep.recording,
      purpose: purpose,
      transcript: '',
      source: purpose == ListenPurpose.complaint ? '' : state.source,
      amplitude: 0.2,
      startedAt: DateTime.now(),
      error: FlowError.none,
      answers: keepAnswers ? state.answers : const [],
      skipped: keepAnswers ? state.skipped : const {},
      followUpsAsked: keepAnswers ? state.followUpsAsked : 0,
      clearAnalysis: purpose == ListenPurpose.complaint,
      clearSaved: purpose == ListenPurpose.complaint,
    );
    final started = await ref.read(sttServiceProvider).start(
      language: _locale,
      onPartial: (partial, amplitude) {
        if (session != _session) return;
        state = state.copyWith(transcript: partial, amplitude: amplitude);
      },
      onFinal: (transcript) {
        if (session != _session) return;
        _onTranscript(transcript);
      },
    );
    if (!started && session == _session && purpose == ListenPurpose.complaint) {
      state = state.copyWith(step: ComplaintFlowStep.error, error: FlowError.repeat);
    } else if (!started && session == _session) {
      state = state.copyWith(
        step: purpose == ListenPurpose.followUp ? ComplaintFlowStep.followUp : ComplaintFlowStep.summary,
      );
    }
  }

  Future<void> finishListening() async {
    final text = state.transcript.trim();
    await ref.read(sttServiceProvider).stop();
    await _onTranscript(text);
  }

  /// A tapped answer, such as “whole lane”, uses the same path as a spoken one.
  Future<void> answerFollowUp(String text) async {
    await ref.read(sttServiceProvider).stop();
    state = state.copyWith(purpose: ListenPurpose.followUp);
    await _onTranscript(text);
  }

  Future<void> _onTranscript(String transcript) async {
    final text = transcript.trim();
    if (state.purpose == ListenPurpose.confirm) {
      await _onConfirm(text);
      return;
    }
    if (text.isEmpty) {
      state = state.copyWith(step: ComplaintFlowStep.error, error: FlowError.repeat);
      return;
    }
    if (state.purpose == ListenPurpose.followUp && isSkipPhrase(text)) {
      final missing = state.analysis?.missingFields ?? const [];
      final field = missing.isEmpty ? null : missing.first;
      final skipped = {...state.skipped, ?field};
      state = state.copyWith(skipped: skipped, transcript: text);
      await _analyze(state.answers, complaintText: state.source);
      return;
    }
    final answers = state.purpose == ListenPurpose.followUp ? [...state.answers, text] : state.answers;
    final source = state.purpose == ListenPurpose.complaint ? text : state.source;
    state = state.copyWith(
      transcript: text,
      source: source,
      answers: answers,
      step: ComplaintFlowStep.analyzing,
    );
    await _analyze(answers, complaintText: source);
  }

  Future<void> skipFollowUp() async {
    final missing = state.analysis?.missingFields ?? const [];
    final field = missing.isEmpty ? null : missing.first;
    if (field == null) return;
    state = state.copyWith(skipped: {...state.skipped, field});
    await _analyze(state.answers, complaintText: state.source);
  }

  Future<void> _analyze(List<String> answers, {String? complaintText}) async {
    final transcript = complaintText ?? state.source;
    state = state.copyWith(step: ComplaintFlowStep.analyzing, answers: answers);
    try {
      final result = await ref.read(llmServiceProvider).analyze(
            transcript: transcript,
            language: _locale,
            answers: answers,
            skipped: state.skipped,
          );
      if (result.isEmergency) {
        state = state.copyWith(step: ComplaintFlowStep.emergency, analysis: result, error: FlowError.none);
        return;
      }
      final asked = state.followUpsAsked + (state.purpose == ListenPurpose.followUp ? 1 : 0);
      if (result.missingFields.isNotEmpty && asked < 3) {
        state = state.copyWith(
          step: ComplaintFlowStep.followUp,
          analysis: result,
          followUpsAsked: state.purpose == ListenPurpose.followUp ? asked : state.followUpsAsked,
          transcript: transcript,
          error: FlowError.none,
        );
        return;
      }
      state = state.copyWith(
        step: ComplaintFlowStep.summary,
        analysis: result,
        transcript: transcript,
        followUpsAsked: asked,
        error: FlowError.none,
      );
    } catch (_) {
      state = state.copyWith(step: ComplaintFlowStep.error, error: FlowError.repeat);
    }
  }

  Future<void> _onConfirm(String text) async {
    switch (parseConfirm(text)) {
      case ConfirmIntent.yes:
        await confirmSummary();
      case ConfirmIntent.no:
        await rejectSummary();
      case ConfirmIntent.unknown:
        state = state.copyWith(step: ComplaintFlowStep.summary, error: FlowError.repeat);
    }
  }

  Future<void> confirmSummary() async {
    final analysis = state.analysis;
    if (analysis == null || analysis.isEmergency) return;
    state = state.copyWith(step: ComplaintFlowStep.saving);
    final saved = await ref.read(complaintRepositoryProvider).save(_complaintFrom(analysis));
    state = state.copyWith(step: ComplaintFlowStep.success, saved: saved, error: FlowError.none);
  }

  Future<void> rejectSummary() async {
    await ref.read(sttServiceProvider).cancel();
    state = const ComplaintFlowState.idle();
  }

  Future<void> reset() async {
    _session++;
    await ref.read(sttServiceProvider).cancel();
    state = const ComplaintFlowState.idle();
  }

  Complaint _complaintFrom(AnalysisResult analysis) {
    final now = DateTime.now();
    return Complaint(
      id: newLocalId(),
      referenceId: newReferenceId(now),
      rawTranscript: state.source,
      language: analysis.language,
      category: analysis.category,
      subIssue: analysis.subIssue,
      subIssueEn: analysis.subIssueEn,
      locationText: analysis.locationText,
      sinceWhen: analysis.sinceWhen,
      urgency: analysis.urgency,
      department: analysis.department,
      departmentEn: analysis.departmentEn,
      portal: analysis.portal,
      portalUrl: analysis.portalUrl,
      portalName: analysis.portalName,
      formalComplaintEn: analysis.formalComplaintEn,
      formalComplaintLocal: analysis.formalComplaintLocal,
      status: ComplaintStatus.filed,
      createdAt: now,
      dueAt: now.add(const Duration(days: 21)),
    );
  }
}
