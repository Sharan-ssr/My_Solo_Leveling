# My Solo Leveling (Flutter) – Current Status

A Solo Leveling “System UI” inspired personal quest tracker:
- Weekly repeating tasks (“quests”) shown on a 24h timeline (5-min grid)
- Tasks can be added, viewed, and marked done/missed (logged per-day)
- Local storage persists tasks/logs across app restarts
- UI includes Daily Quest / Profile / Admin Mode

> Current phase: UI completion (logic for skill polygon growth is paused).

---

## Features Implemented (So Far)

### Daily Quest (Timeline)
- 24h timeline in 5-min steps
- Auto-scroll to current time on today’s tab
- Neon current-time pointer on the dot corresponding to "now"
- Task bubbles appear at the matching slot
- Tap a bubble to expand and see description
- Actions: Done / Missed / Snooze
- Snooze is local-only and repositions the task bubble temporarily

### Tasks (Weekly Template)
- Tasks repeat weekly (Mon..Sun selection)
- Tasks are stored in local JSON storage
- Task template does NOT store status (status is recorded in DailyLog)

### Daily Logging
- When you mark a task done/missed, it is stored as a per-date log
- Logs reset weekly logic is supported by daily log controller (SNOS behavior)

### Profile (UI)
- Character info card (placeholders)
- Skill Map panel (UI-only placeholder; polygon logic later)
- Achievements week scroller (UI + sheet stubs)
- Day history sheet shows tasks and their status from the daily log
- Rewards placeholder panel

### Admin Mode
- Add Skill (stored in skills provider; local persistence can be added later)
- Add Task (creates repeating weekly task template)
- Settings (toggles + sound selection UI; behavior later)
- God Mode locked (shows dialog “Need more level”)

---

## Folder Structure (Current)

lib/
    features/
        shell/
            presentation/
                home_shell.dart
                providers/
                    shell_providers.dart
                pages/
                    daily_quest_page.dart
                    profile_page.dart
                    admin_page.dart
                widgets/
                    header_orb.dart
                    section_bar.dart
                    main_panel.dart
                    day_tabs.dart
                    skill_map_panel.dart
                common/
                s   ystem_widgets.dart
        timeline/
            presentation/
                widgets/
                    timeline_view.dart
                pages/
                    timeline_page.dart

        tasks/
            models/
                task.dart
            providers/
                task_provider.dart
            widgets/
                task_bubble.dart   (if present)

        logs/
        providers/daily_log_provider.dart

        skills/
        models/skill.dart
        providers/skills_provider.dart

        settings/
        models/app_settings.dart
        providers/settings_provider.dart

        core/
            storage/
            local_storage_service.dart
            local_storage_provider.dart
            utils/
            date_time_utils.dart
            week_date_utils.dart


---

## Key Concepts

### 1) Task vs Daily Log
**Task** is a weekly repeating template:
- title
- description
- timeMinutes (minutes from 00:00)
- days (0..6 for Mon..Sun)
- NO status stored on Task

**DailyLog** stores completion status for a date:
- DateKey: YYYY-MM-DD
- Map of taskId -> status data (done/missed/etc)
- Used for history/achievements later

---

## What Controls What

### Shell / Navigation
- `home_shell.dart`  
  Main layout: orb header, section bar, main panel. Opens orb menu.
- `providers/shell_providers.dart`  
  `shellPageProvider` controls current page (DailyQuest/Profile/Admin).  
  `selectedDayIndexProvider` controls which weekday is selected.
- `widgets/header_orb.dart`  
  The orb + player card UI.
- `widgets/section_bar.dart`  
  Title bar (Daily Quest / Profile / Admin Mode).
- `widgets/main_panel.dart`  
  Main container styling (purple system panel).
- `widgets/day_tabs.dart`  
  Weekday tabs (Mo..Su).

### Daily Quest Timeline
- `pages/daily_quest_page.dart`  
  Displays `DayTabs` + `TimelineView`.
- `timeline_view.dart`  
  Timeline list, current-time pointer, auto-scroll logic.  
  Task lane rendering and TaskBubble integration.

### Tasks
- `tasks/models/task.dart`  
  Weekly repeating template class (UUID-based id).
- `tasks/providers/task_provider.dart`  
  Loads tasks from local storage on startup.  
  Persists tasks on add/delete.
- `tasks/widgets/task_bubble.dart`  
  UI bubble for tasks + action buttons (done/missed/snooze).

### Daily Logs
- `logs/providers/daily_log_provider.dart`  
  Stores per-day statuses (done/missed).  
  Used by Timeline and Profile History.

### Admin
- `pages/admin_page.dart`  
  - Add Skill sheet → skillsProvider
  - Add Task sheet → tasksProvider.addTask(Task)
  - Settings sheet → settingsProvider
  - God mode locked dialog

### Profile
- `pages/profile_page.dart`  
  Character info, SkillMapPanel (UI placeholder), achievements scroller, rewards.
- `widgets/skill_map_panel.dart`  
  UI placeholder for future polygon-based skill graph.

### Skills (UI state)
- `skills/models/skill.dart` + `skills/providers/skills_provider.dart`  
  Stores skills list (currently in-memory; can persist later).

### Settings (UI state)
- `settings/models/app_settings.dart` + `settings/providers/settings_provider.dart`  
  Stores toggles and selected sound name.

---

## Local Storage

- `core/storage/local_storage_service.dart`
  - Saves/loads Tasks JSON
  - Saves/loads DailyLog JSON
- `core/storage/local_storage_provider.dart`
  - Provides LocalStorageService via Riverpod

**Testing local storage**
- Run the app
- Add tasks
- Close app completely
- Reopen app
- Tasks should still appear (local JSON persisted)

---

## Running the App

```bash
flutter pub get
flutter run


Next Steps (UI-first plan)


Finish UI polish on all pages:
    Timeline contrast, typography, spacing, orb animations
    Profile panel aesthetics
    Admin sheets look more “System UI” 

Only after UI is stable:
    Implement Skill Map logic:
        3 skills => triangle
        4 => square
        5 => pentagon
        6 => hexagon
        N => N-gon


Store Task categories (skillIds) in Task model
Persist skills list
Achievements and reward logic


Later phases:
Firebase sync
iOS build on Mac / iPhone deployment (or) build android koisk
Background notifications and snooze notifications