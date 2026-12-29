import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';

Future<void> showQuickCaptureSheet(BuildContext context, LifeStore store, {int initialKind = 0}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _QuickCaptureBody(store: store, initialKind: initialKind),
  );
}

class _QuickCaptureBody extends StatefulWidget {
  const _QuickCaptureBody({required this.store, required this.initialKind});
  final LifeStore store;
  final int initialKind;

  @override
  State<_QuickCaptureBody> createState() => _QuickCaptureBodyState();
}

class _QuickCaptureBodyState extends State<_QuickCaptureBody> {
  late int _kind; // 0 Task, 1 Note, 2 Habit, 3 Event, 4 Reminder
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _category = 'Work';
  TaskPriority _priority = TaskPriority.p2;
  HabitKind _habitKind = HabitKind.build;
  String _noteColor = 'default';
  bool _asChecklist = false;
  DateTime _when = DateTime.now().add(const Duration(hours: 1));

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    switch (_kind) {
      case 0:
        widget.store.addTask(
          title: title,
          description: _bodyCtrl.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: _when,
        );
      case 1:
        final checklist = _asChecklist
            ? _bodyCtrl.text
                .split('\n')
                .map((l) => l.trim())
                .where((l) => l.isNotEmpty)
                .toList()
                .asMap()
                .entries
                .map((e) => ChecklistItem(id: 'nc_${e.key}_${DateTime.now().millisecondsSinceEpoch}', text: e.value))
                .toList()
            : const <ChecklistItem>[];
        widget.store.addNote(
          title: title,
          body: _asChecklist ? '' : _bodyCtrl.text.trim(),
          checklist: checklist,
          colorKey: _noteColor,
          labels: [_category],
        );
      case 2:
        widget.store.addHabit(
          title: title,
          category: _category,
          kind: _habitKind,
          stackCue: _bodyCtrl.text.trim(),
        );
      case 3:
        widget.store.addEvent(
          title: title,
          start: _when,
          end: _when.add(const Duration(minutes: 60)),
          category: _category,
          notes: _bodyCtrl.text.trim(),
        );
      default:
        widget.store.addReminder(
          title: title,
          fireAt: _when,
          category: _category,
        );
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "$title"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    const kinds = ['Task', 'Note', 'Habit', 'Event', 'Remind'];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 22 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Quick Capture',
              style: TextStyle(color: c.ink, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(kinds.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(kinds[i]),
                      selected: _kind == i,
                      onSelected: (_) => setState(() => _kind = i),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: switch (_kind) {
                  0 => 'What needs to be done?',
                  1 => 'Note title...',
                  2 => 'Habit name...',
                  3 => 'Event title...',
                  _ => 'Remind me to...',
                },
              ),
            ),
            const SizedBox(height: 10),
            if (_kind != 4)
              TextField(
                controller: _bodyCtrl,
                maxLines: _kind == 1 ? 3 : 2,
                decoration: InputDecoration(
                  hintText: switch (_kind) {
                    1 => _asChecklist
                        ? 'One checklist item per line...'
                        : 'Write a quick note or outline...',
                    2 => 'Cue / habit stack (e.g., after morning coffee)',
                    _ => 'Details or notes (optional)',
                  },
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ['Work', 'Health', 'Learning', 'Personal'].map((cat) {
                return ChoiceChip(
                  label: Text(cat, style: const TextStyle(fontSize: 12)),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
            if (_kind == 0) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: TaskPriority.values.map((p) {
                  return ChoiceChip(
                    label: Text(p.name.toUpperCase(), style: const TextStyle(fontSize: 11.5)),
                    selected: _priority == p,
                    onSelected: (_) => setState(() => _priority = p),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
            if (_kind == 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Checklist', style: TextStyle(fontSize: 12)),
                    selected: _asChecklist,
                    onSelected: (v) => setState(() => _asChecklist = v),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 8),
                  ...['default', 'emerald', 'cobalt', 'amber', 'coral', 'teal'].map((k) {
                    final dot = k == 'default' ? c.slate : c.categoryColor(
                      switch (k) {
                        'emerald' => 'health',
                        'cobalt' => 'work',
                        'amber' => 'personal',
                        'coral' => 'urgent',
                        _ => 'learning',
                      },
                    );
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InkWell(
                        onTap: () => setState(() => _noteColor = k),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: dot,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _noteColor == k ? c.ink : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
            if (_kind == 2) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Build'),
                    selected: _habitKind == HabitKind.build,
                    onSelected: (_) => setState(() => _habitKind = HabitKind.build),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Reduce'),
                    selected: _habitKind == HabitKind.reduce,
                    onSelected: (_) => setState(() => _habitKind = HabitKind.reduce),
                  ),
                ],
              ),
            ],
            if (_kind == 0 || _kind == 3 || _kind == 4) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.bolt_rounded, size: 15),
                    label: const Text('+1h', style: TextStyle(fontSize: 12)),
                    onPressed: () => setState(() => _when = DateTime.now().add(const Duration(hours: 1))),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.wb_sunny_outlined, size: 15),
                    label: const Text('Tomorrow 9am', style: TextStyle(fontSize: 12)),
                    onPressed: () {
                      final n = DateTime.now();
                      setState(() => _when = DateTime(n.year, n.month, n.day + 1, 9, 0));
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text('Save ${kinds[_kind]}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
