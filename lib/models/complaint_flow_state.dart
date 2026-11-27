import 'analysis_result.dart';
import 'complaint.dart';
import 'enums.dart';

enum FlowError { none, repeat }

class ComplaintFlowState {
  const ComplaintFlowState({
    required this.step,
    required this.purpose,
    required this.transcript,
    required this.source,
    required this.amplitude,
    required this.startedAt,
    required this.answers,
    required this.skipped,
    required this.followUpsAsked,
    required this.analysis,
    required this.saved,
    required this.error,
  });

  const ComplaintFlowState.idle()
      : step = ComplaintFlowStep.idle,
        purpose = ListenPurpose.complaint,
        transcript = '',
        source = '',
        amplitude = 0,
        startedAt = null,
        answers = const [],
        skipped = const {},
        followUpsAsked = 0,
        analysis = null,
        saved = null,
        error = FlowError.none;

  final ComplaintFlowStep step;
  final ListenPurpose purpose;
  final String transcript;
  final String source;
  final double amplitude;
  final DateTime? startedAt;
  final List<String> answers;
  final Set<String> skipped;
  final int followUpsAsked;
  final AnalysisResult? analysis;
  final Complaint? saved;
  final FlowError error;

  ComplaintFlowState copyWith({
    ComplaintFlowStep? step,
    ListenPurpose? purpose,
    String? transcript,
    String? source,
    double? amplitude,
    DateTime? startedAt,
    bool clearStartedAt = false,
    List<String>? answers,
    Set<String>? skipped,
    int? followUpsAsked,
    AnalysisResult? analysis,
    bool clearAnalysis = false,
    Complaint? saved,
    bool clearSaved = false,
    FlowError? error,
  }) {
    return ComplaintFlowState(
      step: step ?? this.step,
      purpose: purpose ?? this.purpose,
      transcript: transcript ?? this.transcript,
      source: source ?? this.source,
      amplitude: amplitude ?? this.amplitude,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      answers: answers ?? this.answers,
      skipped: skipped ?? this.skipped,
      followUpsAsked: followUpsAsked ?? this.followUpsAsked,
      analysis: clearAnalysis ? null : (analysis ?? this.analysis),
      saved: clearSaved ? null : (saved ?? this.saved),
      error: error ?? this.error,
    );
  }
}
