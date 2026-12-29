import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});
  final LifeStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final now = DateTime.now();
    final buildHabits = store.habits.where((h) => h.kind == HabitKind.build).toList();
    final reduceHabits = store.habits.where((h) => h.kind == HabitKind.reduce).toList();
    final avg30 = store.habits.isEmpty
        ? 0.0
        : store.habits.map((h) => h.completionRate(30)).reduce((a, b) => a + b) /
            store.habits.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary card
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProgressRing(
                          value: avg30,
                          color: c.emerald,
                          size: 74,
                          strokeWidth: 7,
                          subLabel: '30D AVG',
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Consistency Overview',
                                style: TextStyle(color: c.ink, fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${store.habits.where((h) => h.isDoneOn(now)).length} of ${store.habits.length} completed today · Best streak ${store.bestCurrentStreak} days',
                                style: TextStyle(color: c.inkMuted, fontSize: 12.5),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  StatusPill(label: '${buildHabits.length} Build', color: c.emerald),
                                  StatusPill(label: '${reduceHabits.length} Reduce', color: c.coral),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '12-Week Activity Heatmap',
                      style: TextStyle(color: c.inkFaint, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ContributionHeatmap(values: store.heatmap84Days, accent: c.emerald),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SectionHeader(title: 'Positive Habits to Build', subtitle: 'Tap check circle to log today'),
              const SizedBox(height: 10),
              ...buildHabits.map((h) => _HabitCard(store: store, habit: h, now: now)),
              const SizedBox(height: 18),

              SectionHeader(title: 'Habits to Reduce', subtitle: 'Log each day you stayed on track'),
              const SizedBox(height: 10),
              ...reduceHabits.map((h) => _HabitCard(store: store, habit: h, now: now)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.store,
    required this.habit,
    required this.now,
  });

  final LifeStore store;
  final HabitItem habit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final done = habit.isDoneOn(now);
    final accent = habit.kind == HabitKind.reduce ? c.coral : c.emerald;
    final streak = habit.currentStreak(now);
    final rate30 = (habit.completionRate(30, now) * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => store.toggleHabitForDay(habit.id, now),
                  borderRadius: BorderRadius.circular(99),
                  child: Icon(
                    done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: done ? accent : c.inkFaint,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: TextStyle(color: c.ink, fontSize: 14.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${habit.preferredTime} · ${habit.targetPerWeek}×/wk${habit.stackCue.isNotEmpty ? " · ${habit.stackCue}" : ""}',
                        style: TextStyle(color: c.inkFaint, fontSize: 11.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: '${streak}d',
                  color: c.amber,
                  icon: Icons.local_fire_department_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Last 7 days mini dot strip
            Row(
              children: [
                ...List.generate(7, (i) {
                  final d = now.subtract(Duration(days: 6 - i));
                  final hit = habit.isDoneOn(d);
                  final frozen = habit.freezeDates.contains(dateKey(d));
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => store.toggleHabitForDay(habit.id, d),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: hit
                              ? accent
                              : (frozen ? c.cobalt.withValues(alpha: 0.35) : c.surfaceElevated),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            '${d.day}',
                            style: TextStyle(
                              color: hit ? (context.isDarkMode ? const Color(0xFF062118) : Colors.white) : c.inkFaint,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                Text(
                  '$rate30% / 30d',
                  style: TextStyle(
                    color: c.inkMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    store.addFreezeDay(habit.id, now);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Freeze day applied to protect streak')),
                    );
                  },
                  icon: Icon(Icons.ac_unit_rounded, size: 17, color: c.cobalt),
                  tooltip: 'Apply freeze day',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
