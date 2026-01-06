import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logs/providers/daily_log_provider.dart';
import '../models/task.dart';

class TaskActionSheet extends ConsumerWidget {
  const TaskActionSheet({super.key, required this.task, required this.dateKey});

  final Task task;
  final String dateKey;

  static const panelBg = Color(0xFF170B2A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(dailyLogProvider);
    final entry = logs[dateKey]?[task.id];

    final TaskStatus status = entry?.status ?? TaskStatus.pending;

    final isLocked = status != TaskStatus.pending;
    final statusLabel = status == TaskStatus.done
        ? 'DONE'
        : status == TaskStatus.missed
        ? 'MISSED'
        : 'PENDING';

    return Container(
      color: panelBg,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              task.title.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.085),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.14)),
              ),
              child: Text(
                task.description.isEmpty ? '—' : task.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.94),
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  height: 1.38,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ✅ Locked state: no undo, no buttons
            if (isLocked) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.14)),
                ),
                child: Text(
                  'STATUS: $statusLabel\nNo undo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.90),
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.10),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.white.withOpacity(0.14)),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.check_circle,
                      label: 'DONE',
                      onTap: () {
                        Navigator.of(context).pop();
                        ref
                            .read(dailyLogProvider.notifier)
                            .setStatus(dateKey, task.id, TaskStatus.done);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.snooze,
                      label: 'SNOOZE',
                      onTap: () async {
                        Navigator.of(context).pop();
                        final minutes = await _pickSnoozeMinutes(context);
                        if (minutes == null) return;
                        ref
                            .read(dailyLogProvider.notifier)
                            .snooze(dateKey, task.id, minutes);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.cancel,
                      label: 'MISS',
                      onTap: () {
                        Navigator.of(context).pop();
                        ref
                            .read(dailyLogProvider.notifier)
                            .setStatus(dateKey, task.id, TaskStatus.missed);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'No undo. Choose wisely.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.58),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<int?> _pickSnoozeMinutes(BuildContext context) async {
    return showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: panelBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        Widget item(int m) => ListTile(
          leading: const Icon(Icons.snooze, color: Color(0xFFD7B6FF)),
          title: Text(
            'Snooze $m minutes',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          onTap: () => Navigator.of(context).pop(m),
        );

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(5),
              item(10),
              item(15),
              item(20),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.10),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withOpacity(0.14)),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}
