import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/complaint/controller/complaint_flow_controller.dart';
import '../../features/complaint/view/emergency_view.dart';
import '../../features/complaint/view/follow_up_view.dart';
import '../../features/complaint/view/success_view.dart';
import '../../features/complaint/view/summary_view.dart';
import '../../features/complaint/view/thinking_view.dart';
import '../../features/demo/view/demo_view.dart';
import '../../features/escalation/view/escalation_view.dart';
import '../../features/my_complaints/view/complaint_detail_view.dart';
import '../../features/my_complaints/view/my_complaints_view.dart';
import '../../features/onboarding/controller/settings_controller.dart';
import '../../features/onboarding/view/language_view.dart';
import '../../features/record/view/home_view.dart';
import '../../features/record/view/listening_view.dart';
import '../../models/complaint_flow_state.dart';
import '../../models/enums.dart';
import '../../services/tts_service.dart';
import '../l10n/app_localizations.dart';
import '../widgets/sh_toast.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(settingsProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/language',
    refreshListenable: refresh,
    redirect: (context, state) {
      final settings = ref.read(settingsProvider).value;
      if (settings == null) return null;
      final path = state.matchedLocation;
      if (path == '/demo' || path == '/emergency') return null;
      if (!settings.languageChosen && path != '/language') return '/language';
      if (settings.languageChosen && path == '/language') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/language', builder: (context, state) => const LanguageView()),
      GoRoute(path: '/demo', builder: (context, state) => const DemoView()),
      GoRoute(path: '/emergency', builder: (context, state) => const EmergencyView()),
      ShellRoute(
        builder: (context, state, child) => FlowShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeView()),
          GoRoute(path: '/listen', builder: (context, state) => const ListeningView()),
          GoRoute(path: '/thinking', builder: (context, state) => const ThinkingView()),
          GoRoute(path: '/follow-up', builder: (context, state) => const FollowUpView()),
          GoRoute(path: '/summary', builder: (context, state) => const SummaryView()),
          GoRoute(path: '/success', builder: (context, state) => const SuccessView()),
          GoRoute(path: '/complaints', builder: (context, state) => const MyComplaintsView()),
          GoRoute(
            path: '/complaints/:id',
            builder: (context, state) => ComplaintDetailView(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/appeal/:id',
            builder: (context, state) => EscalationView(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
});

class FlowShell extends ConsumerWidget {
  const FlowShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(complaintFlowProvider, (previous, next) {
      if (previous?.step == next.step && previous?.error == next.error) return;
      if (next.step == ComplaintFlowStep.error) {
        final l10n = AppLocalizations.of(context);
        showShToast(context, l10n.pleaseRepeat, error: true);
        ref.read(ttsServiceProvider).speak(l10n.pleaseRepeat, ref.read(settingsProvider).value?.locale ?? 'hi');
        if (GoRouterState.of(context).uri.path != '/') context.go('/');
        return;
      }
      final target = _routeFor(next);
      if (target == null) return;
      final current = GoRouterState.of(context).uri.path;
      if (current != target) context.go(target);
    });
    return child;
  }

  String? _routeFor(ComplaintFlowState state) {
    if (state.step == ComplaintFlowStep.recording && state.purpose == ListenPurpose.followUp) {
      return '/follow-up';
    }
    if (state.step == ComplaintFlowStep.recording && state.purpose == ListenPurpose.confirm) {
      return '/summary';
    }
    return switch (state.step) {
      ComplaintFlowStep.recording => '/listen',
      ComplaintFlowStep.transcribing || ComplaintFlowStep.analyzing || ComplaintFlowStep.saving => '/thinking',
      ComplaintFlowStep.followUp => '/follow-up',
      ComplaintFlowStep.summary => '/summary',
      ComplaintFlowStep.success => '/success',
      ComplaintFlowStep.emergency => '/emergency',
      _ => null,
    };
  }
}
