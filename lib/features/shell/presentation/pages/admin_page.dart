import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:my_solo_leveling/features/settings/providers/settings_provider.dart';
import 'package:my_solo_leveling/features/skills/models/skill.dart';
import 'package:my_solo_leveling/features/skills/providers/skills_provider.dart';

import '../common/system_widgets.dart';
import '../../../tasks/models/task.dart';
import '../../../tasks/providers/task_provider.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  static const neon = Color(0xFFB400FF);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: neon.withOpacity(0.25)),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          children: [
            const SystemTitle(title: 'ADMIN MODE'),
            const SizedBox(height: 12),

            _AdminCard(
              title: 'Add Skill',
              subtitle:
                  'Create skill categories (OSCP, Gym, Guitar, Blender...)',
              icon: Icons.auto_fix_high,
              onTap: () => _openAddSkill(context, ref),
            ),
            const SizedBox(height: 12),

            _AdminCard(
              title: 'Add Task',
              subtitle: 'Create quests with time, days and categories',
              icon: Icons.playlist_add,
              onTap: () => _openAddTask(context, ref),
            ),
            const SizedBox(height: 12),

            _AdminCard(
              title: 'Edit Tasks',
              subtitle: 'View by day. Edit or remove from a specific day.',
              icon: Icons.edit_calendar,
              onTap: () => _openEditTasks(context, ref),
            ),
            const SizedBox(height: 12),

            _AdminCard(
              title: 'Settings',
              subtitle: 'Notifications, sounds, and locked modes',
              icon: Icons.settings,
              onTap: () => _openSettings(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- ADD SKILL ----------------

  Future<void> _openAddSkill(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetTitle('ADD SKILL'),
                const SizedBox(height: 12),
                NeoField(controller: nameCtrl, label: 'Skill Name'),
                const SizedBox(height: 10),
                NeoField(
                  controller: descCtrl,
                  label: 'Description',
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: NeoButton(
                        label: 'Cancel',
                        filled: false,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NeoButton(
                        label: 'Add Skill',
                        filled: true,
                        onTap: () {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;

                          final id = DateTime.now().microsecondsSinceEpoch
                              .toString();
                          ref
                              .read(skillsProvider.notifier)
                              .addSkill(
                                Skill(
                                  id: id,
                                  name: name,
                                  description: descCtrl.text.trim(),
                                ),
                              );

                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- ADD TASK ----------------

  Future<void> _openAddTask(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    final selectedDays = <int>{};
    final selectedSkillIds = <String>{};

    final todayIdx = DateTime.now().weekday; // 1..7
    final todayMonFirst = (todayIdx + 6) % 7; // 0..6 Mon..Sun
    selectedDays.add(todayMonFirst);

    TimeOfDay pickedTime = TimeOfDay.now();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        final skills = ref.watch(skillsProvider);

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              18 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: StatefulBuilder(
              builder: (context, setState) {
                Future<void> pickTime() async {
                  final res = await showTimePicker(
                    context: context,
                    initialTime: pickedTime,
                  );
                  if (res != null) setState(() => pickedTime = res);
                }

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SheetTitle('ADD TASK'),
                      const SizedBox(height: 12),

                      NeoField(controller: titleCtrl, label: 'Title'),
                      const SizedBox(height: 10),
                      NeoField(
                        controller: descCtrl,
                        label: 'Description',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),

                      const SheetSectionTitle('Time'),
                      const SizedBox(height: 8),
                      _RowTile(
                        label: 'Selected Time',
                        value: pickedTime.format(context),
                        icon: Icons.schedule,
                        onTap: pickTime,
                      ),

                      const SizedBox(height: 12),
                      const SheetSectionTitle('Days'),
                      const SizedBox(height: 8),
                      _DayChips(
                        selected: selectedDays,
                        onToggle: (i) => setState(() {
                          if (selectedDays.contains(i)) {
                            selectedDays.remove(i);
                          } else {
                            selectedDays.add(i);
                          }
                        }),
                      ),

                      const SizedBox(height: 12),
                      const SheetSectionTitle('Category (Skills)'),
                      const SizedBox(height: 8),
                      if (skills.isEmpty)
                        Text(
                          'No skills yet. Add skills first.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.70),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final s in skills)
                              _SkillChip(
                                label: s.name,
                                selected: selectedSkillIds.contains(s.id),
                                onTap: () => setState(() {
                                  if (selectedSkillIds.contains(s.id)) {
                                    selectedSkillIds.remove(s.id);
                                  } else {
                                    selectedSkillIds.add(s.id);
                                  }
                                }),
                              ),
                          ],
                        ),

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: NeoButton(
                              label: 'Cancel',
                              filled: false,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: NeoButton(
                              label: 'Add Task',
                              filled: true,
                              onTap: () {
                                final title = titleCtrl.text.trim();
                                if (title.isEmpty) return;
                                if (selectedDays.isEmpty) return;

                                final timeMinutes =
                                    pickedTime.hour * 60 + pickedTime.minute;

                                final task = Task(
                                  title: title,
                                  description: descCtrl.text.trim(),
                                  timeMinutes: timeMinutes,
                                  days: selectedDays.toList()..sort(),
                                );

                                ref.read(tasksProvider.notifier).addTask(task);
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ---------------- EDIT TASKS ----------------
  // ✅ This sheet WATCHES tasksProvider inside the builder so it auto-refreshes.

  Future<void> _openEditTasks(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _EditTasksSheet(),
    );
  }

  // ---------------- SETTINGS ----------------

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        final s = ref.watch(settingsProvider);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetTitle('SETTINGS'),
                const SizedBox(height: 12),

                _ToggleTile(
                  title: 'Notification Sound',
                  value: s.notificationSoundEnabled,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .setNotificationSoundEnabled(v),
                ),
                _ToggleTile(
                  title: 'Lock Screen Notifications',
                  value: s.lockScreenNotifications,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .setLockScreenNotifications(v),
                ),
                _ToggleTile(
                  title: 'In-App Sound',
                  value: s.inAppSound,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setInAppSound(v),
                ),

                const SizedBox(height: 10),
                _RowTile(
                  label: 'Notification Sound',
                  value: s.notificationSoundName,
                  icon: Icons.music_note,
                  onTap: () => _pickSound(context, ref),
                ),

                const SizedBox(height: 10),
                _LockedTile(
                  title: 'God Mode',
                  subtitle: 'Requires higher level',
                  onTap: () => _showLocked(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickSound(BuildContext context, WidgetRef ref) async {
    const sounds = [
      'System Pulse',
      'Neon Spark',
      'Dungeon Alarm',
      'Hunter Alert',
      'Silent (Vibrate only)',
    ];

    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetTitle('SELECT SOUND'),
              const SizedBox(height: 10),
              for (final s in sounds)
                ListTile(
                  leading: const Icon(
                    Icons.music_note,
                    color: Color(0xFFD7B6FF),
                  ),
                  title: Text(
                    s,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(s),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      ref.read(settingsProvider.notifier).setSoundName(picked);
    }
  }

  Future<void> _showLocked(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0D0718),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'LOCKED',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
          ),
          content: Text(
            'Need more level to go into this.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFFD7B6FF)),
              ),
            ),
          ],
        );
      },
    );
  }
}

// =========================
// Edit Tasks Sheet (refresh-safe)
// =========================

class _EditTasksSheet extends ConsumerWidget {
  const _EditTasksSheet();

  static const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  String _hhmm(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          14,
          10,
          14,
          18 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            const SheetTitle('EDIT TASKS'),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: 7,
                itemBuilder: (context, dayIndex) {
                  final dayTasks =
                      tasks.where((t) => t.days.contains(dayIndex)).toList()
                        ..sort(
                          (a, b) => a.timeMinutes.compareTo(b.timeMinutes),
                        );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFB400FF).withOpacity(0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labels[dayIndex],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (dayTasks.isEmpty)
                            Text(
                              'No tasks.',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.65),
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          else
                            for (final t in dayTasks) ...[
                              _EditTaskTile(
                                title: t.title,
                                subtitle:
                                    '${_hhmm(t.timeMinutes)} • ${t.days.length} day(s)',
                                onEdit: () =>
                                    _openEditSingleTask(context, ref, t),
                                onRemoveFromThisDay: () => ref
                                    .read(tasksProvider.notifier)
                                    .removeDayFromTask(t.id, dayIndex),
                                onDeleteTemplate: () =>
                                    _confirmDeleteTemplate(context, ref, t.id),
                              ),
                              const SizedBox(height: 8),
                            ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteTemplate(
    BuildContext context,
    WidgetRef ref,
    String taskId,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D0718),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'DELETE TEMPLATE?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'This removes it from ALL days.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFFD7B6FF)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (ok == true) {
      ref.read(tasksProvider.notifier).deleteTask(taskId);
    }
  }

  Future<void> _openEditSingleTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final titleCtrl = TextEditingController(text: task.title);
    final descCtrl = TextEditingController(text: task.description);

    final selectedDays = <int>{...task.days};
    TimeOfDay pickedTime = TimeOfDay(
      hour: task.timeMinutes ~/ 60,
      minute: task.timeMinutes % 60,
    );

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              18 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: StatefulBuilder(
              builder: (context, setState) {
                Future<void> pickTime() async {
                  final res = await showTimePicker(
                    context: context,
                    initialTime: pickedTime,
                  );
                  if (res != null) setState(() => pickedTime = res);
                }

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SheetTitle('EDIT TASK'),
                      const SizedBox(height: 12),

                      NeoField(controller: titleCtrl, label: 'Title'),
                      const SizedBox(height: 10),
                      NeoField(
                        controller: descCtrl,
                        label: 'Description',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),

                      const SheetSectionTitle('Time'),
                      const SizedBox(height: 8),
                      _RowTile(
                        label: 'Selected Time',
                        value: pickedTime.format(context),
                        icon: Icons.schedule,
                        onTap: pickTime,
                      ),

                      const SizedBox(height: 12),
                      const SheetSectionTitle('Days'),
                      const SizedBox(height: 8),
                      _DayChips(
                        selected: selectedDays,
                        onToggle: (i) => setState(() {
                          if (selectedDays.contains(i)) {
                            selectedDays.remove(i);
                          } else {
                            selectedDays.add(i);
                          }
                        }),
                      ),

                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: NeoButton(
                              label: 'Cancel',
                              filled: false,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: NeoButton(
                              label: 'Save',
                              filled: true,
                              onTap: () {
                                final title = titleCtrl.text.trim();
                                if (title.isEmpty) return;
                                if (selectedDays.isEmpty) return;

                                final timeMinutes =
                                    pickedTime.hour * 60 + pickedTime.minute;

                                ref
                                    .read(tasksProvider.notifier)
                                    .updateTask(
                                      task.copyWith(
                                        title: title,
                                        description: descCtrl.text.trim(),
                                        timeMinutes: timeMinutes,
                                        days: selectedDays.toList()..sort(),
                                      ),
                                    );

                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tip: To remove from one day only, use the day list delete.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _EditTaskTile extends StatelessWidget {
  const _EditTaskTile({
    required this.title,
    required this.subtitle,
    required this.onEdit,
    required this.onRemoveFromThisDay,
    required this.onDeleteTemplate,
  });

  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onRemoveFromThisDay;
  final VoidCallback onDeleteTemplate;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: neon.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.68),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: onEdit,
            icon: const Icon(Icons.edit, color: Color(0xFFD7B6FF)),
          ),
          IconButton(
            tooltip: 'Remove from this day',
            onPressed: onRemoveFromThisDay,
            icon: const Icon(Icons.remove_circle, color: Colors.orangeAccent),
          ),
          IconButton(
            tooltip: 'Delete template (all days)',
            onPressed: onDeleteTemplate,
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}

// ---------- small widgets (AdminPage-local) ----------

class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: neon.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: neon.withOpacity(0.18),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: neon.withOpacity(0.45)),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.70),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.55)),
          ],
        ),
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: neon.withOpacity(0.22)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFD7B6FF)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Colors.white.withOpacity(0.70),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.55)),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neon.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LockedTile extends StatelessWidget {
  const _LockedTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: neon.withOpacity(0.18)),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock, color: Color(0xFFD7B6FF)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayChips extends StatelessWidget {
  const _DayChips({required this.selected, required this.onToggle});

  final Set<int> selected;
  final void Function(int) onToggle;

  static const labels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(7, (i) {
        final isOn = selected.contains(i);
        return GestureDetector(
          onTap: () => onToggle(i),
          child: Container(
            width: 56,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isOn
                  ? neon.withOpacity(0.30)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isOn ? neon.withOpacity(0.70) : neon.withOpacity(0.18),
              ),
            ),
            child: Text(
              labels[i].toUpperCase(),
              style: TextStyle(
                color: isOn ? Colors.white : Colors.white.withOpacity(0.80),
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const neon = Color(0xFFB400FF);

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? neon.withOpacity(0.28)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? neon.withOpacity(0.72) : neon.withOpacity(0.18),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white.withOpacity(0.80),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
