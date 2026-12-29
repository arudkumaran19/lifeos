import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class TodayDashboardScreen extends StatelessWidget {
  const TodayDashboardScreen({
    super.key,
    required this.store,
    required this.onOpenAnalytics,
    required this.onSwitchTab,
  });

  final LifeStore store;
  final VoidCallback onOpenAnalytics;
  final ValueChanged<int> onSwitchTab;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final now = DateTime.now();
    final todayTasks = store.todayTasks;
    final doneTasks = todayTasks.where((t) => t.isCompleted).length;
    final habitsDone = store.habits.where((h) => h.isDoneOn(now)).length;
    final todayEvents = store.eventsOnDay(now);
    final nextEvent = todayEvents.where((e) => e.end.isAfter(now)).firstOrNull ?? todayEvents.firstOrNull;
    final activeReminders = store.activeReminders.take(3).toList();
    final topInsight = store.insights.firstOrNull;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting header
              Text(
                '${_greeting()}, ${store.settings.userName}',
                style: TextStyle(
                  color: c.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '${formatShortDate(now)} · ${store.overdueTasks.length} overdue',
                    style: TextStyle(
                      color: store.overdueTasks.isNotEmpty ? c.coral : c.inkMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onOpenAnalytics,
                    borderRadius: BorderRadius.circular(99),
                    child: StatusPill(
                      label: 'Deep Insights',
                      color: c.cobalt,
                      icon: Icons.insights_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tier 1: Daily Pulse Card
              SurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ProgressRing(
                          value: store.dailyFocusScore,
                          color: c.emerald,
                          size: 92,
                          strokeWidth: 9,
                          subLabel: 'FOCUS',
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Pulse',
                                style: TextStyle(
                                  color: c.ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _PulseRow(
                                label: 'Tasks',
                                value: '$doneTasks / ${todayTasks.length}',
                                progress: store.todayTaskRatio,
                                color: c.cobalt,
                              ),
                              const SizedBox(height: 8),
                              _PulseRow(
                                label: 'Habits',
                                value: '$habitsDone / ${store.habits.length}',
                                progress: store.todayHabitRatio,
                                color: c.emerald,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  StatusPill(
                                    label: '${store.bestCurrentStreak}d best streak',
                                    color: c.amber,
                                    icon: Icons.local_fire_department_rounded,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (nextEvent != null) ...[
                      const SizedBox(height: 14),
                      Divider(color: c.border),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => onSwitchTab(3),
                        borderRadius: BorderRadius.circular(12),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 36,
                              decoration: BoxDecoration(
                                color: c.categoryColor(nextEvent.category),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'NEXT UP · ${formatTime(nextEvent.start)} – ${formatTime(nextEvent.end)}',
                                    style: TextStyle(
                                      color: c.inkFaint,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    nextEvent.title,
                                    style: TextStyle(
                                      color: c.ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: c.inkFaint, size: 20),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Active Habit Streaks (1-tap toggle)
              SectionHeader(
                title: 'Habit Check-Ins',
                subtitle: 'Tap to log today or protect streaks',
                actionLabel: 'All habits',
                onAction: () => onSwitchTab(2),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: store.habits.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final h = store.habits[idx];
                    final done = h.isDoneOn(now);
                    final accent = h.kind == HabitKind.reduce ? c.coral : c.emerald;
                    return InkWell(
                      onTap: () => store.toggleHabitForDay(h.id, now),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 150,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: done ? accent.withValues(alpha: 0.14) : c.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: done ? accent.withValues(alpha: 0.55) : c.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: done ? accent : c.inkFaint,
                                  size: 18,
                                ),
                                const Spacer(),
                                Text(
                                  '${h.currentStreak()}d',
                                  style: TextStyle(
                                    color: done ? accent : c.amber,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              h.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.ink,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              // Personalized Insight banner
              if (topInsight != null) ...[
                SurfaceCard(
                  onTap: onOpenAnalytics,
                  padding: const EdgeInsets.all(14),
                  color: c.surfaceElevated,
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: c.cobalt.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.auto_awesome_rounded, color: c.cobalt, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${topInsight.title} · ${topInsight.metricBadge}',
                              style: TextStyle(
                                color: c.cobalt,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              topInsight.summary,
                              style: TextStyle(color: c.ink, fontSize: 12.5, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, color: c.inkFaint, size: 14),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
              ],

              // Actionable Reminders
              if (activeReminders.isNotEmpty) ...[
                SectionHeader(
                  title: 'Actionable Reminders',
                  subtitle: 'Complete or snooze directly',
                ),
                const SizedBox(height: 10),
                ...activeReminders.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Icon(Icons.notifications_active_outlined,
                                color: c.amber, size: 19),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.title,
                                    style: TextStyle(
                                      color: c.ink,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${formatTime(r.fireAt)} · ${r.category}',
                                    style: TextStyle(color: c.inkFaint, fontSize: 11.5),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                store.snoozeReminder(r.id, const Duration(minutes: 15));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Snoozed for 15 minutes')),
                                );
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: c.inkMuted,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: Size.zero,
                              ),
                              child: const Text('15m', style: TextStyle(fontSize: 12)),
                            ),
                            IconButton(
                              onPressed: () => store.completeReminder(r.id),
                              icon: Icon(Icons.check_circle_outline_rounded,
                                  color: c.emerald, size: 22),
                              tooltip: 'Mark Done',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 16),
              ],

              // Unified Activity Timeline
              SectionHeader(
                title: "Today's Timeline",
                subtitle: 'Events and prioritized tasks',
                actionLabel: 'Calendar',
                onAction: () => onSwitchTab(3),
              ),
              const SizedBox(height: 10),
              SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    ...todayEvents.take(4).map((e) => _TimelineRow(
                          time: formatTime(e.start),
                          title: e.title,
                          subtitle: e.location.isEmpty ? e.source : '${e.location} · ${e.source}',
                          color: c.categoryColor(e.category),
                        )),
                    if (todayTasks.isNotEmpty) Divider(color: c.border, height: 18),
                    ...todayTasks.take(4).map((t) => InkWell(
                          onTap: () => store.toggleTaskComplete(t.id),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Icon(
                                  t.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: t.isCompleted
                                      ? c.emerald
                                      : (t.isOverdue ? c.coral : priorityColor(c, t.priority)),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    t.title,
                                    style: TextStyle(
                                      color: t.isCompleted ? c.inkFaint : c.ink,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      decoration:
                                          t.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (t.isOverdue && !t.isCompleted)
                                  StatusPill(label: 'Overdue', color: c.coral)
                                else
                                  Text(
                                    priorityLabel(t.priority),
                                    style: TextStyle(
                                      color: priorityColor(c, t.priority),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Active Goals
              SectionHeader(
                title: 'Goal Progress',
                subtitle: 'Linked to tasks and habits',
                actionLabel: 'Analytics',
                onAction: onOpenAnalytics,
              ),
              const SizedBox(height: 10),
              ...store.goals.map((g) {
                final col = c.categoryColor(g.category);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                g.title,
                                style: TextStyle(
                                  color: c.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${(g.progress * 100).round()}%',
                              style: TextStyle(
                                color: col,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(g.targetLabel, style: TextStyle(color: c.inkFaint, fontSize: 12)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: g.progress,
                            minHeight: 6,
                            backgroundColor: c.surfaceElevated,
                            valueColor: AlwaysStoppedAnimation<Color>(col),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulseRow extends StatelessWidget {
  const _PulseRow({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  final String label;
  final String value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: TextStyle(color: c.inkMuted, fontSize: 12)),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                color: c.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: c.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String time;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            child: Text(
              time,
              style: TextStyle(
                color: c.inkFaint,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Container(
            width: 3,
            height: 30,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                Text(subtitle, style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
