import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.store});
  final LifeStore store;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _view = 'Today'; // Today | Upcoming | Overdue | All
  String _categoryFilter = 'All';
  bool _calendarMode = false;
  DateTime _selectedDay = DateTime.now();

  List<TaskItem> _filtered() {
    final now = DateTime.now();
    return widget.store.tasks.where((t) {
      if (_categoryFilter != 'All' && t.category != _categoryFilter) return false;
      if (_calendarMode) {
        return t.dueDate != null && isSameDay(t.dueDate!, _selectedDay);
      }
      return switch (_view) {
        'Today' => t.dueDate != null && isSameDay(t.dueDate!, now) || t.isOverdue,
        'Upcoming' => !t.isCompleted &&
            t.dueDate != null &&
            t.dueDate!.isAfter(DateTime(now.year, now.month, now.day, 23, 59)),
        'Overdue' => t.isOverdue,
        _ => true,
      };
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        return a.priority.index.compareTo(b.priority.index);
      });
  }

  void _showTaskDetails(TaskItem t) {
    final c = context.life;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final live = widget.store.tasks.where((x) => x.id == t.id).firstOrNull;
            if (live == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      StatusPill(label: priorityLabel(live.priority), color: priorityColor(c, live.priority)),
                      const SizedBox(width: 8),
                      StatusPill(label: live.category, color: c.categoryColor(live.category)),
                      if (live.deferCount > 0) ...[
                        const SizedBox(width: 8),
                        StatusPill(label: 'Deferred ${live.deferCount}×', color: c.amber),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    live.title,
                    style: TextStyle(color: c.ink, fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  if (live.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(live.description, style: TextStyle(color: c.inkMuted, fontSize: 13.5)),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TaskStatus.values.map((s) {
                      final active = live.status == s;
                      return ChoiceChip(
                        label: Text(taskStatusLabel(s)),
                        selected: active,
                        onSelected: (_) => widget.store.updateTaskStatus(live.id, s),
                      );
                    }).toList(),
                  ),
                  if (live.subtasks.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Subtasks', style: TextStyle(color: c.inkFaint, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    ...live.subtasks.map((st) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          value: st.done,
                          title: Text(
                            st.title,
                            style: TextStyle(
                              color: st.done ? c.inkFaint : c.ink,
                              decoration: st.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          onChanged: (_) => widget.store.toggleSubtask(live.id, st.id),
                        )),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            widget.store.deferTask(live.id);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Deferred to tomorrow (tracked in insights)')),
                            );
                          },
                          icon: const Icon(Icons.schedule_send_rounded, size: 17),
                          label: const Text('Defer +1d'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            final now = DateTime.now();
                            final start = DateTime(now.year, now.month, now.day, now.hour + 1, 0);
                            widget.store.timeBlockTaskToCalendar(live.id, start);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Time-blocked at ${formatTime(start)}')),
                            );
                          },
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          label: const Text('Time-Block'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final items = _filtered();
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Today', 'Upcoming', 'Overdue', 'All'].map((v) {
                          final active = !_calendarMode && _view == v;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(v),
                              selected: active,
                              onSelected: (_) => setState(() {
                                _calendarMode = false;
                                _view = v;
                              }),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _calendarMode = !_calendarMode),
                    icon: Icon(
                      _calendarMode ? Icons.view_list_rounded : Icons.calendar_view_week_rounded,
                      color: _calendarMode ? c.cobalt : c.inkMuted,
                    ),
                    tooltip: 'Toggle List / Calendar view',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Work', 'Health', 'Learning', 'Personal'].map((cat) {
                    final selected = _categoryFilter == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat, style: const TextStyle(fontSize: 12)),
                        selected: selected,
                        onSelected: (_) => setState(() => _categoryFilter = cat),
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (_calendarMode) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final d = today.add(Duration(days: i - 1));
                      final selected = isSameDay(d, _selectedDay);
                      const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                      return InkWell(
                        onTap: () => setState(() => _selectedDay = d),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 50,
                          decoration: BoxDecoration(
                            color: selected ? c.cobalt : c.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: selected ? c.cobalt : c.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                days[d.weekday - 1],
                                style: TextStyle(
                                  color: selected ? Colors.white70 : c.inkFaint,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${d.day}',
                                style: TextStyle(
                                  color: selected ? Colors.white : c.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (items.isEmpty)
                SurfaceCard(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.task_alt_rounded, color: c.emerald, size: 36),
                        const SizedBox(height: 8),
                        Text('No tasks in this view', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('Use Quick Capture (+) to add one anytime.', style: TextStyle(color: c.inkFaint, fontSize: 12)),
                      ],
                    ),
                  ),
                )
              else
                ...items.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SurfaceCard(
                        onTap: () => _showTaskDetails(t),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => widget.store.toggleTaskComplete(t.id),
                                  borderRadius: BorderRadius.circular(99),
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 2, right: 10),
                                    child: Icon(
                                      t.isCompleted
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      color: t.isCompleted
                                          ? c.emerald
                                          : (t.isOverdue ? c.coral : priorityColor(c, t.priority)),
                                      size: 22,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.title,
                                        style: TextStyle(
                                          color: t.isCompleted ? c.inkFaint : c.ink,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          decoration:
                                              t.isCompleted ? TextDecoration.lineThrough : null,
                                        ),
                                      ),
                                      if (t.description.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          t.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: c.inkMuted, fontSize: 12),
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          StatusPill(
                                            label: priorityLabel(t.priority),
                                            color: priorityColor(c, t.priority),
                                          ),
                                          StatusPill(
                                            label: t.category,
                                            color: c.categoryColor(t.category),
                                          ),
                                          if (t.dueDate != null)
                                            StatusPill(
                                              label: t.isOverdue
                                                  ? 'Overdue · ${formatShortDate(t.dueDate!)}'
                                                  : formatShortDate(t.dueDate!),
                                              color: t.isOverdue ? c.coral : c.slate,
                                            ),
                                          if (t.recurrence != RecurrenceKind.none)
                                            StatusPill(
                                              label: t.recurrence.name,
                                              color: c.teal,
                                              icon: Icons.repeat_rounded,
                                            ),
                                          if (t.deferCount >= 2)
                                            StatusPill(
                                              label: 'Deferred ${t.deferCount}×',
                                              color: c.amber,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (t.subtasks.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const SizedBox(width: 32),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: t.subtaskProgress,
                                        minHeight: 4,
                                        backgroundColor: c.surfaceElevated,
                                        valueColor: AlwaysStoppedAnimation<Color>(c.cobalt),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${t.subtasks.where((s) => s.done).length}/${t.subtasks.length}',
                                    style: TextStyle(color: c.inkFaint, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }
}
