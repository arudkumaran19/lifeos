import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});
  final LifeStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String _mode = 'Day'; // Day | Week | Month
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final dayEvents = widget.store.eventsOnDay(_selected);
    final dayTasks = widget.store.tasks
        .where((t) => t.dueDate != null && isSameDay(t.dueDate!, _selected))
        .toList();
    final dayHabits = widget.store.habits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ...['Day', 'Week', 'Month'].map((m) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(m),
                          selected: _mode == m,
                          onSelected: (_) => setState(() => _mode = m),
                        ),
                      )),
                  const Spacer(),
                  Text(
                    formatShortDate(_selected),
                    style: TextStyle(color: c.inkMuted, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_mode == 'Month') _buildMonthGrid(c) else _buildWeekStrip(c),
              const SizedBox(height: 18),

              SectionHeader(
                title: 'Unified Schedule · ${formatShortDate(_selected)}',
                subtitle: '${dayEvents.length} events · ${dayTasks.length} tasks',
              ),
              const SizedBox(height: 10),

              if (dayEvents.isEmpty && dayTasks.isEmpty)
                SurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Open day — tap + to schedule an event or time-block a task.',
                      style: TextStyle(color: c.inkFaint, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else ...[
                ...dayEvents.map((e) {
                  final col = c.categoryColor(e.category);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 66,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatTime(e.start),
                                  style: TextStyle(
                                    color: c.ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  formatTime(e.end),
                                  style: TextStyle(color: c.inkFaint, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 4,
                            height: 40,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: col,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.title,
                                  style: TextStyle(
                                    color: c.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    StatusPill(label: e.source, color: e.source == 'Google Calendar' ? c.cobalt : c.teal),
                                    if (e.location.isNotEmpty)
                                      Text(e.location, style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (dayTasks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SectionHeader(title: 'Tasks Due', subtitle: 'Connected to this date'),
                  const SizedBox(height: 8),
                  ...dayTasks.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SurfaceCard(
                          onTap: () => widget.store.toggleTaskComplete(t.id),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                t.isCompleted ? Icons.check_circle_rounded : Icons.circle_outlined,
                                color: t.isCompleted ? c.emerald : priorityColor(c, t.priority),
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
                                    decoration: t.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                              StatusPill(label: '${t.durationMinutes}m', color: c.slate),
                            ],
                          ),
                        ),
                      )),
                ],
              ],

              const SizedBox(height: 14),
              SectionHeader(title: 'Habit Target Windows', subtitle: 'Daily rhythm'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: dayHabits.map((h) {
                  final done = h.isDoneOn(_selected);
                  final col = h.kind == HabitKind.reduce ? c.coral : c.emerald;
                  return InkWell(
                    onTap: () => widget.store.toggleHabitForDay(h.id, _selected),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: done ? col.withValues(alpha: 0.16) : c.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: done ? col : c.border),
                      ),
                      child: Text(
                        '${h.preferredTime} · ${h.title}',
                        style: TextStyle(
                          color: done ? col : c.inkMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeekStrip(LifeColors c) {
    final start = _selected.subtract(Duration(days: _selected.weekday - 1));
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (i) {
        final d = start.add(Duration(days: i));
        final selected = isSameDay(d, _selected);
        final hasEvents = widget.store.eventsOnDay(d).isNotEmpty;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: () => setState(() => _selected = d),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? c.cobalt : c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? c.cobalt : c.border),
                ),
                child: Column(
                  children: [
                    Text(
                      names[i],
                      style: TextStyle(
                        color: selected ? Colors.white70 : c.inkFaint,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${d.day}',
                      style: TextStyle(
                        color: selected ? Colors.white : c.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasEvents
                            ? (selected ? Colors.white : c.emerald)
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMonthGrid(LifeColors c) {
    final first = DateTime(_selected.year, _selected.month, 1);
    final daysInMonth = DateTime(_selected.year, _selected.month + 1, 0).day;
    final offset = first.weekday - 1;
    final cells = offset + daysInMonth;

    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cells,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemBuilder: (context, idx) {
          if (idx < offset) return const SizedBox.shrink();
          final dayNum = idx - offset + 1;
          final d = DateTime(_selected.year, _selected.month, dayNum);
          final selected = isSameDay(d, _selected);
          final hasEvents = widget.store.eventsOnDay(d).isNotEmpty;
          return InkWell(
            onTap: () => setState(() => _selected = d),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(
                color: selected ? c.cobalt : c.surfaceElevated.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$dayNum',
                    style: TextStyle(
                      color: selected ? Colors.white : c.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (hasEvents)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? Colors.white : c.emerald,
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
