import 'package:material_ui/material_ui.dart';

import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';
import 'habits_screen.dart';
import 'notes_screen.dart';
import 'quick_capture_sheet.dart';
import 'settings_sync_screen.dart';
import 'tasks_screen.dart';
import 'today_dashboard_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});
  final LifeStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static const _titles = ['LifeOS', 'Tasks', 'Habits', 'Calendar', 'Notes'];

  void _openAnalytics() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AnalyticsScreen(store: widget.store)),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SettingsSyncScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.life;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final screens = [
          TodayDashboardScreen(
            store: widget.store,
            onOpenAnalytics: _openAnalytics,
            onSwitchTab: (i) => setState(() => _tab = i),
          ),
          TasksScreen(store: widget.store),
          HabitsScreen(store: widget.store),
          CalendarScreen(store: widget.store),
          NotesScreen(store: widget.store),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                if (_tab == 0) ...[
                  Container(
                    width: 26,
                    height: 26,
                    margin: const EdgeInsets.only(right: 9),
                    decoration: BoxDecoration(
                      color: c.emerald.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.hub_rounded, color: c.emerald, size: 17),
                  ),
                ],
                Text(_titles[_tab]),
              ],
            ),
            actions: [
              IconButton(
                onPressed: _openAnalytics,
                icon: const Icon(Icons.insights_rounded),
                tooltip: 'Analytics & Insights',
              ),
              IconButton(
                onPressed: _openSettings,
                icon: const Icon(Icons.tune_rounded),
                tooltip: 'Settings & Sync',
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: IndexedStack(index: _tab, children: screens),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              final defaultKind = switch (_tab) {
                1 => 0,
                2 => 2,
                3 => 3,
                4 => 1,
                _ => 0,
              };
              showQuickCaptureSheet(context, widget.store, initialKind: defaultKind);
            },
            backgroundColor: c.emerald,
            foregroundColor: context.isDarkMode ? const Color(0xFF062118) : Colors.white,
            elevation: 2,
            tooltip: 'Quick Capture',
            child: const Icon(Icons.add_rounded, size: 28),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.border, width: 1)),
            ),
            child: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              backgroundColor: c.surface,
              indicatorColor: c.emerald.withValues(alpha: 0.16),
              height: 68,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.check_circle_outline_rounded),
                  selectedIcon: Icon(Icons.check_circle_rounded),
                  label: 'Tasks',
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_fire_department_outlined),
                  selectedIcon: Icon(Icons.local_fire_department_rounded),
                  label: 'Habits',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_today_rounded),
                  label: 'Calendar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.sticky_note_2_outlined),
                  selectedIcon: Icon(Icons.sticky_note_2_rounded),
                  label: 'Notes',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
