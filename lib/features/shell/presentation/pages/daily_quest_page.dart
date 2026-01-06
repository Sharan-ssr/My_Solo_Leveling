import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/shell_providers.dart';
import '../widgets/day_tabs.dart';
import '../../../timeline/presentation/widgets/timeline_view.dart';

class DailyQuestPage extends ConsumerWidget {
  const DailyQuestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDayIndexProvider);

    return Column(
      children: [
        const SizedBox(height: 12),
        DayTabs(
          selectedIndex: selected,
          onChanged: (i) =>
              ref.read(selectedDayIndexProvider.notifier).state = i,
        ),
        const SizedBox(height: 6),
        Expanded(child: TimelineView(selectedDayIndex: selected)),
      ],
    );
  }
}
