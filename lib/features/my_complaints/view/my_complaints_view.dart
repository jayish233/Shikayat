import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/category_style.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/sh_theme.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/sh_badge.dart';
import '../../../core/widgets/sh_card.dart';
import '../../../core/widgets/speak_bar.dart';
import '../../../models/complaint.dart';
import '../../../models/enums.dart';
import '../../../services/complaint_repository.dart';
import '../../../services/stt_service.dart';
import '../../../services/tts_service.dart';
import '../../demo/controller/demo_clock.dart';
import '../../onboarding/controller/settings_controller.dart';
import '../complaint_list.dart';

class MyComplaintsView extends ConsumerStatefulWidget {
  const MyComplaintsView({super.key});

  @override
  ConsumerState<MyComplaintsView> createState() => _MyComplaintsViewState();
}

class _MyComplaintsViewState extends ConsumerState<MyComplaintsView> {
  ComplaintFilter _filter = ComplaintFilter.all;
  var _listening = false;
  List<Complaint> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await ref.read(complaintRepositoryProvider).list();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _ask() async {
    final locale = ref.read(settingsProvider).value?.locale ?? 'hi';
    final l10n = AppLocalizations.of(context);
    HapticFeedback.mediumImpact();
    setState(() => _listening = true);
    final started = await ref.read(sttServiceProvider).start(
      language: locale,
      onPartial: (partial, amplitude) {},
      onFinal: (text) async {
        final shown = visibleComplaints(_items, ref.read(demoClockProvider), ComplaintFilter.all);
        final match = matchComplaint(shown, text);
        final message = match == null
            ? l10n.noComplaints
            : l10n.statusAnswer(match.titleFor(locale), statusLabel(l10n, match.status), match.departmentFor(locale));
        await ref.read(ttsServiceProvider).speak(message, locale);
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!started && mounted) setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsProvider).value?.locale ?? 'hi';
    final offset = ref.watch(demoClockProvider);
    final shown = visibleComplaints(_items, offset, _filter);
    final all = visibleComplaints(_items, offset, ComplaintFilter.all);
    final open = all.where((item) => item.status.isOpen).length;
    final resolved = all.length - open;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.arrow_back),
                        style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                      ),
                      Expanded(child: Text(l10n.myComplaints, style: ShText.h1)),
                    ],
                  ),
                  SpeakBar(text: l10n.askStatus, locale: locale, autoplay: false),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip(l10n.filterAll, all.length, ComplaintFilter.all),
                      _filterChip(l10n.filterOpen, open, ComplaintFilter.open),
                      _filterChip(l10n.filterResolved, resolved, ComplaintFilter.resolved),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final item in shown) ...[
                    _ComplaintCard(item: item, locale: locale),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            Text(l10n.askStatus, style: ShText.body.copyWith(color: ShColors.mutedForeground), textAlign: TextAlign.center),
            MicButton(
              visual: _listening ? MicVisual.listening : MicVisual.idle,
              label: l10n.askStatus,
              onPressed: _ask,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, int count, ComplaintFilter filter) {
    final selected = _filter == filter;
    return ChoiceChip(
      label: Text('$label · $count', style: ShText.label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = filter),
      selectedColor: ShColors.primarySoft,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}

class _ComplaintCard extends ConsumerWidget {
  const _ComplaintCard({required this.item, required this.locale});

  final Complaint item;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final days = DateTime.now().add(Duration(days: ref.watch(demoClockProvider))).difference(item.createdAt).inDays;
    final when = days <= 0 ? l10n.today : l10n.daysAgo(days);
    final detail = switch (item.status) {
      ComplaintStatus.overdue => l10n.noReplyDays(days),
      ComplaintStatus.inProgress => l10n.sentToEngineer,
      _ => l10n.waitingReply,
    };
    return ShCard(
      borderColor: item.status == ComplaintStatus.overdue ? ShColors.warning : ShColors.border,
      onTap: () => context.go('/complaints/${item.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(categoryIcon(item.category), color: ShColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(item.titleFor(locale), style: ShText.h2)),
              ShBadge(label: statusLabel(l10n, item.status), status: item.status),
            ],
          ),
          const SizedBox(height: 8),
          Text('${item.referenceId} · ${item.departmentFor(locale)}', style: ShText.body.copyWith(color: ShColors.mutedForeground)),
          const SizedBox(height: 4),
          Text('$when · $detail', style: ShText.body),
          if (item.isSample) ...[
            const SizedBox(height: 8),
            Text(l10n.sample, style: ShText.label.copyWith(color: ShColors.mutedForeground)),
          ],
          if (item.status == ComplaintStatus.overdue) ...[
            const SizedBox(height: 8),
            Text(l10n.appeal, style: ShText.label.copyWith(color: ShColors.warning, fontSize: 18)),
          ],
        ],
      ),
    );
  }
}
