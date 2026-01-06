import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../widgets/day_selector.dart';
import '../widgets/timeline_view.dart';
import '../../../tasks/widgets/add_task_sheet.dart';

class TimelinePage extends ConsumerStatefulWidget {
  const TimelinePage({super.key});

  @override
  ConsumerState<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends ConsumerState<TimelinePage> {
  late int selectedDayIndex; // 0..6 (Mon..Sun)

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    selectedDayIndex = DateTimeUtils.weekdayIndexMondayFirst(now.weekday);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Solo Leveling'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: false,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  builder: (_) =>
                      AddTaskSheet(initialDayIndex: selectedDayIndex),
                );
              },
              icon: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            DaySelector(
              selectedIndex: selectedDayIndex,
              onChanged: (i) => setState(() => selectedDayIndex = i),
            ),
            const SizedBox(height: 8),
            Expanded(child: TimelineView(selectedDayIndex: selectedDayIndex)),
          ],
        ),
      ),
    );
  }
}
