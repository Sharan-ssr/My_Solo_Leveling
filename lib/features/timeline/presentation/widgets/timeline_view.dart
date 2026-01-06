import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/utils/week_date_utils.dart';
import '../../../logs/providers/daily_log_provider.dart';
import '../../../tasks/models/task.dart';
import '../../../tasks/providers/task_provider.dart';
import '../../../tasks/widgets/task_action_sheet.dart';
import '../../../tasks/widgets/task_chip.dart';

class TimelineView extends ConsumerStatefulWidget {
  const TimelineView({super.key, required this.selectedDayIndex});
  final int selectedDayIndex; // 0..6 (Mon..Sun)

  @override
  ConsumerState<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends ConsumerState<TimelineView> {
  static const int stepMinutes = 5;

  // ✅ IMPORTANT: bigger row height so bubbles have room
  static const double stepRowHeight = 58;

  final ScrollController _controller = ScrollController();
  bool _didAutoScroll = false;

  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoScrollToFocus(animate: false);
      Future.delayed(const Duration(milliseconds: 80), () {
        if (mounted) _autoScrollToFocus(animate: false);
      });
    });

    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void didUpdateWidget(covariant TimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDayIndex != widget.selectedDayIndex) {
      _didAutoScroll = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _autoScrollToFocus(animate: true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  int get _todayIndex =>
      WeekDateUtils.weekdayIndexMondayFirst(DateTime.now().weekday);

  bool get _isTodaySelected => widget.selectedDayIndex == _todayIndex;

  int get _nowMinutes => _now.hour * 60 + _now.minute;

  int get _nowSlotMinutes => (_nowMinutes ~/ stepMinutes) * stepMinutes;

  double _minutesToOffsetPx(int minutes) {
    final slot = (minutes ~/ stepMinutes) * stepMinutes;
    return (slot / stepMinutes) * stepRowHeight;
  }

  void _autoScrollToFocus({required bool animate}) {
    if (_didAutoScroll) return;
    if (!_controller.hasClients) return;

    final now = DateTime.now();
    final selectedDate = WeekDateUtils.dateForSelectedTab(
      now,
      widget.selectedDayIndex,
    );
    final dateKey = WeekDateUtils.dateKey(selectedDate);

    final tasks = ref.read(tasksProvider);
    final logs = ref.read(dailyLogProvider);

    final dayTimes =
        tasks.where((t) => t.days.contains(widget.selectedDayIndex)).map((t) {
          final snooze = logs[dateKey]?[t.id]?.snoozedUntilMinutes;
          return snooze ?? t.timeMinutes;
        }).toList()..sort();

    int focusMinutes;

    // ✅ RULE: If today tab is selected, ALWAYS focus NOW (never tasks).
    if (_isTodaySelected) {
      focusMinutes = _nowSlotMinutes;
    } else {
      // Other days: focus first task if any, else top
      focusMinutes = dayTimes.isNotEmpty ? dayTimes.first : 0;
    }

    final offset = _minutesToOffsetPx(focusMinutes);
    final target = (offset - 260).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );

    if (animate) {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    } else {
      _controller.jumpTo(target);
    }

    _didAutoScroll = true;
  }

  @override
  Widget build(BuildContext context) {
    const nowNeon = Color(0xFF00FFD1); // neon mint
    final now = DateTime.now();
    final selectedDate = WeekDateUtils.dateForSelectedTab(
      now,
      widget.selectedDayIndex,
    );
    final dateKey = WeekDateUtils.dateKey(selectedDate);

    return ListView.builder(
      controller: _controller,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: (24 * 60) ~/ stepMinutes,
      itemExtent: stepRowHeight,
      itemBuilder: (context, i) {
        final minuteOfDay = i * stepMinutes;
        final isHour = minuteOfDay % 60 == 0;

        final isNowSlot = _isTodaySelected && minuteOfDay == _nowSlotMinutes;

        final dotSize = isHour ? 10.0 : 6.0;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 102,
              child: Row(
                children: [
                  if (isNowSlot)
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: nowNeon.withOpacity(0.14),
                        border: Border.all(color: nowNeon.withOpacity(0.55)),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 14,
                            spreadRadius: 3,
                            color: nowNeon.withOpacity(0.30),
                          ),
                        ],
                      ),
                      child: const Text(
                        '➤',
                        style: TextStyle(
                          color: nowNeon,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          height: 1.0,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.55),
                      ),
                    ),
                  const SizedBox(width: 10),
                  if (isHour)
                    Expanded(
                      child: Text(
                        DateTimeUtils.hourLabel(minuteOfDay ~/ 60),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.0,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withOpacity(0.92),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _TaskLane(
                selectedDayIndex: widget.selectedDayIndex,
                minuteOfDay: minuteOfDay,
                stepMinutes: stepMinutes,
                dateKey: dateKey,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TaskLane extends ConsumerWidget {
  const _TaskLane({
    required this.selectedDayIndex,
    required this.minuteOfDay,
    required this.stepMinutes,
    required this.dateKey,
  });

  final int selectedDayIndex;
  final int minuteOfDay;
  final int stepMinutes;
  final String dateKey;

  Color _colorForStatus(TaskStatus s) {
    switch (s) {
      case TaskStatus.done:
        return Colors.green;
      case TaskStatus.missed:
        return Colors.red;
      case TaskStatus.pending:
      // ignore: unreachable_switch_default
      default:
        return Colors.deepPurple;
    }
  }

  String _hhmm(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final logs = ref.watch(dailyLogProvider);

    final matching = tasks.where((t) {
      if (!t.days.contains(selectedDayIndex)) return false;

      final snooze = logs[dateKey]?[t.id]?.snoozedUntilMinutes;
      final effectiveTime = snooze ?? t.timeMinutes;

      final snapped = (effectiveTime ~/ stepMinutes) * stepMinutes;
      return snapped == minuteOfDay;
    }).toList();

    if (matching.isEmpty) return const SizedBox();

    matching.sort((a, b) {
      final sa = logs[dateKey]?[a.id]?.snoozedUntilMinutes ?? a.timeMinutes;
      final sb = logs[dateKey]?[b.id]?.snoozedUntilMinutes ?? b.timeMinutes;
      final c1 = sa.compareTo(sb);
      if (c1 != 0) return c1;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            for (final t in matching) ...[
              Builder(
                builder: (context) {
                  final entry = logs[dateKey]?[t.id];
                  final status = entry?.status ?? TaskStatus.pending;
                  final effectiveTime =
                      entry?.snoozedUntilMinutes ?? t.timeMinutes;

                  // ✅ wider + bigger text, 2 lines allowed in TaskChip
                  return SizedBox(
                    width: 260,
                    child: TaskChip(
                      text: '${_hhmm(effectiveTime)} • ${t.title}',
                      color: _colorForStatus(status),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(22),
                            ),
                          ),
                          builder: (_) =>
                              TaskActionSheet(task: t, dateKey: dateKey),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
            ],
          ],
        ),
      ),
    );
  }
}
