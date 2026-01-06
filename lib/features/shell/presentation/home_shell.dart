import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/shell_providers.dart';
import 'widgets/header_orb.dart';
import 'widgets/main_panel.dart';
import 'widgets/section_bar.dart';

import 'pages/admin_page.dart';
import 'pages/daily_quest_page.dart';
import 'pages/profile_page.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const int level = 100; // later: computed
  static const String userName = 'PLAYER';
  static const String rankName = 'ELITE';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(shellPageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF08050F),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            children: [
              HeaderOrb(
                userName: userName,
                subline: '${rankName.toUpperCase()} • LV $level',
                level: level,
                onOrbTap: () => _openOrbMenu(context, ref),
              ),
              const SizedBox(height: 25),
              SectionBar(title: _pageTitle(page)),
              const SizedBox(height: 14),
              Expanded(
                child: MainPanel(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: switch (page) {
                      ShellPage.dailyQuest => const DailyQuestPage(
                        key: ValueKey('daily'),
                      ),
                      ShellPage.profile => const ProfilePage(
                        key: ValueKey('profile'),
                      ),
                      ShellPage.admin => const AdminPage(
                        key: ValueKey('admin'),
                      ),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _pageTitle(ShellPage p) {
    switch (p) {
      case ShellPage.dailyQuest:
        return 'Daily Quest';
      case ShellPage.profile:
        return 'Profile';
      case ShellPage.admin:
        return 'Admin Mode';
    }
  }

  Future<void> _openOrbMenu(BuildContext context, WidgetRef ref) async {
    final picked = await showModalBottomSheet<ShellPage>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF0D0718),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        Widget item({
          required IconData icon,
          required String title,
          required String subtitle,
          required ShellPage value,
        }) {
          return ListTile(
            leading: Icon(icon, color: const Color(0xFFD7B6FF)),
            title: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(color: Colors.white.withOpacity(0.65)),
            ),
            onTap: () => Navigator.of(context).pop(value),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                icon: Icons.person,
                title: 'Profile',
                subtitle: 'Bio, skills, achievements, rewards',
                value: ShellPage.profile,
              ),
              item(
                icon: Icons.track_changes,
                title: 'Daily Quest',
                subtitle: 'Timeline quests for this week',
                value: ShellPage.dailyQuest,
              ),
              item(
                icon: Icons.admin_panel_settings,
                title: 'Admin Mode',
                subtitle: 'Manage skills, tasks, settings',
                value: ShellPage.admin,
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      ref.read(shellPageProvider.notifier).state = picked;
    }
  }
}
