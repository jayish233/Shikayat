import 'package:flutter/material.dart';

import '../theme/sh_theme.dart';

class TimelineStep {
  const TimelineStep({required this.title, required this.detail, this.current = false});

  final String title;
  final String detail;
  final bool current;
}

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: steps[i].current ? ShColors.warning : ShColors.muted,
                      border: Border.all(color: steps[i].current ? ShColors.warning : ShColors.border, width: 2),
                    ),
                  ),
                  if (i != steps.length - 1) Container(width: 2, height: 48, color: ShColors.border),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].title, style: ShText.label.copyWith(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text(steps[i].detail, style: ShText.body.copyWith(color: ShColors.mutedForeground)),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
