import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/analysis_result.dart';
import 'local_analyzer.dart';
import 'routing_service.dart';
import 'supabase_service.dart';

final llmServiceProvider = Provider<LlmService>((ref) => LlmService(ref));

class LlmService {
  LlmService(this.ref);

  final Ref ref;

  Future<AnalysisResult> analyze({
    required String transcript,
    required String language,
    List<String> answers = const [],
    Set<String> skipped = const {},
  }) async {
    final table = await ref.read(routingTableProvider.future);
    if (ref.read(supabaseReadyProvider)) {
      final remote = await _remote(transcript, language, answers, skipped);
      if (remote != null) return remote;
    }
    return LocalComplaintAnalyzer(table).analyze(
      transcript: transcript,
      language: language,
      answers: answers,
      skipped: skipped,
    );
  }

  Future<AnalysisResult?> _remote(
    String transcript,
    String language,
    List<String> answers,
    Set<String> skipped,
  ) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await Supabase.instance.client.functions.invoke(
          'analyze-complaint',
          body: {
            'transcript': transcript,
            'language': language,
            'answers': answers,
            'skipped': skipped.toList(),
          },
        );
        final data = response.data;
        if (data is Map && data['data'] is Map) {
          return AnalysisResult.fromJson(Map<String, dynamic>.from(data['data'] as Map));
        }
      } catch (_) {}
    }
    return null;
  }
}
