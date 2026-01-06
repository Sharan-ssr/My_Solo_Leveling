//import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_solo_leveling/features/shell/presentation/widgets/skill_map_panel.dart';

import '../common/system_widgets.dart';
import '../providers/shell_providers.dart';

// Optional if you already have logs/tasks providers:
// If these paths differ in your repo, adjust them.
import '../../../tasks/providers/task_provider.dart';
import '../../../logs/providers/daily_log_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const neon = Color(0xFFB400FF);
    final startDate = ref.watch(profileStartDateProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: neon.withOpacity(0.25)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
            children: [
              const SystemTitle(title: 'PROFILE'),
              const SizedBox(height: 12),

              const GlassCard(
                title: 'Character Info',
                child: Column(
                  children: [
                    KVRow(k: 'Age', v: '—'),
                    KVRow(k: 'Height', v: '—'),
                    KVRow(k: 'Date of Birth', v: '—'),
                    KVRow(k: 'Weight', v: '—'),
                    KVRow(k: 'Group', v: '—'),
                    SizedBox(height: 10),
                    MultilineBox(
                      label: 'Description',
                      value:
                          'Add your character description here (game/anime style).',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              const SkillMapPanel(),

              const SizedBox(height: 14),

              GlassCard(
                title: 'Achievements',
                subtitle: 'Tap a week → pick a day → view history.',
                child: _WeekScroller(
                  startDate: startDate,
                  onWeekTap: (weekIndex, weekStart) {
                    _openWeekDaysSheet(context, ref, weekIndex, weekStart);
                  },
                ),
              ),

              const SizedBox(height: 14),

              const GlassCard(
                title: 'Rewards',
                subtitle: 'Weekly rewards will show here.',
                child: _RewardsPlaceholder(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openWeekDaysSheet(
    BuildContext context,
    WidgetRef ref,
    int weekIndex,
    DateTime weekStart,
  ) async {
    const neon = Color(0xFFB400FF);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'WEEK ${weekIndex + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: 7,
                  itemBuilder: (context, i) {
                    final d = days[i];
                    final label = _weekdayShort(d.weekday);

                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        _openDayHistorySheet(context, ref, d);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: neon.withOpacity(0.30)),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${d.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openDayHistorySheet(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        // These providers should exist in your project.
        // If your actual daily log provider differs, adjust.
        final tasks = ref.watch(tasksProvider);
        final logs = ref.watch(dailyLogProvider);

        final dateKey = _dateKey(date);
        final dayLogs = logs[dateKey];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'HISTORY • ${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),

                if (tasks.isEmpty)
                  Text(
                    'No tasks yet.',
                    style: TextStyle(color: Colors.white.withOpacity(0.72)),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final t = tasks[i];
                        final status = _safeStatus(dayLogs, t.id);

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFB400FF).withOpacity(0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                status,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 10),
                Text(
                  'This will become the real quest history viewer (done/missed + details).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.60)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _weekdayShort(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'MON';
      case DateTime.tuesday:
        return 'TUE';
      case DateTime.wednesday:
        return 'WED';
      case DateTime.thursday:
        return 'THU';
      case DateTime.friday:
        return 'FRI';
      case DateTime.saturday:
        return 'SAT';
      case DateTime.sunday:
      default:
        return 'SUN';
    }
  }

  static String _dateKey(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y-$m-$dd';
  }

  static String _safeStatus(dynamic dayLogs, String taskId) {
    try {
      if (dayLogs == null) return 'PENDING';
      final entry = dayLogs[taskId];
      if (entry == null) return 'PENDING';

      final s = (entry['status'] ?? entry.status ?? 'pending')
          .toString()
          .toLowerCase();
      if (s.contains('done')) return 'DONE';
      if (s.contains('miss')) return 'MISSED';
      return 'PENDING';
    } catch (_) {
      return 'PENDING';
    }
  }
}

class _WeekScroller extends StatelessWidget {
  const _WeekScroller({required this.startDate, required this.onWeekTap});

  final DateTime startDate;
  final void Function(int weekIndex, DateTime weekStart) onWeekTap;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);
    final today = DateTime.now();
    final cleanStart = DateTime(startDate.year, startDate.month, startDate.day);
    final cleanToday = DateTime(today.year, today.month, today.day);

    final daysDiff = cleanToday.difference(cleanStart).inDays;
    final totalWeeks = (daysDiff ~/ 7) + 1;
    final weeksToShow = totalWeeks < 4 ? 4 : totalWeeks;

    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: weeksToShow,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final weekStart = cleanStart.add(Duration(days: i * 7));
          final isCurrentWeek =
              cleanToday.isAfter(weekStart) &&
              cleanToday.isBefore(weekStart.add(const Duration(days: 7)));

          return GestureDetector(
            onTap: () => onWeekTap(i, weekStart),
            child: Container(
              width: 110,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isCurrentWeek ? 0.10 : 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCurrentWeek
                      ? neon.withOpacity(0.55)
                      : neon.withOpacity(0.22),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WEEK ${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${weekStart.day}/${weekStart.month}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RewardsPlaceholder extends StatelessWidget {
  const _RewardsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      alignment: Alignment.center,
      child: Text(
        'Rewards UI will update weekly.\n(We’ll connect it to achievements later.)',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withOpacity(0.70),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ignore: unused_element
// class _HexagonPainter extends CustomPainter {
//   _HexagonPainter({
//     required this.border,
//     required this.glow,
//     required this.fill,
//   });

//   final Color border;
//   final Color glow;
//   final Color fill;

//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final r = size.shortestSide * 0.38;

//     final path = Path();
//     for (int i = 0; i < 6; i++) {
//       final angle = (math.pi / 3) * i - (math.pi / 6);
//       final p = Offset(
//         center.dx + r * math.cos(angle),
//         center.dy + r * math.sin(angle),
//       );
//       if (i == 0) {
//         path.moveTo(p.dx, p.dy);
//       } else {
//         path.lineTo(p.dx, p.dy);
//       }
//     }
//     path.close();

//     canvas.drawPath(path, Paint()..color = fill);

//     canvas.drawPath(
//       path,
//       Paint()
//         ..color = glow
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 10,
//     );

//     canvas.drawPath(
//       path,
//       Paint()
//         ..color = border
//         ..style = PaintingStyle.stroke
//         ..strokeWidth = 2.2,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
