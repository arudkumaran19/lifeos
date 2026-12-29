import 'package:material_ui/material_ui.dart';

import '../core/models/models.dart';
import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.store});
  final LifeStore store;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _query = '';
  String _labelFilter = 'All';

  void _openNoteSheet(NoteItem note) {
    final c = context.life;
    final isDark = context.isDarkMode;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final live = widget.store.notes.where((x) => x.id == note.id).firstOrNull;
            if (live == null) return const SizedBox.shrink();
            return Container(
              decoration: BoxDecoration(
                color: c.noteTint(live.colorKey, isDark),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (live.isLongForm)
                          StatusPill(label: 'Long-form', color: c.teal, icon: Icons.article_outlined)
                        else
                          StatusPill(label: 'Quick note', color: c.slate),
                        const Spacer(),
                        IconButton(
                          onPressed: () => widget.store.toggleNotePin(live.id),
                          icon: Icon(
                            live.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                            color: live.pinned ? c.amber : c.inkMuted,
                          ),
                          tooltip: 'Pin note',
                        ),
                      ],
                    ),
                    Text(
                      live.title,
                      style: TextStyle(color: c.ink, fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    if (live.body.isNotEmpty)
                      Text(
                        live.body,
                        style: TextStyle(color: c.ink.withValues(alpha: 0.9), fontSize: 14, height: 1.5),
                      ),
                    if (live.checklist.isNotEmpty)
                      ...live.checklist.map((item) => CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            value: item.checked,
                            title: Text(
                              item.text,
                              style: TextStyle(
                                color: item.checked ? c.inkFaint : c.ink,
                                decoration: item.checked ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            onChanged: (_) => widget.store.toggleNoteChecklistItem(live.id, item.id),
                          )),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...live.labels.map((l) => StatusPill(label: '#$l', color: c.cobalt)),
                        if (live.linkedTaskId != null)
                          StatusPill(label: 'Linked Task', color: c.emerald, icon: Icons.link_rounded),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              widget.store.addReminder(
                                title: live.title,
                                fireAt: DateTime.now().add(const Duration(hours: 2)),
                                linkedType: 'note',
                                linkedId: live.id,
                              );
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Reminder created (+2h)')),
                              );
                            },
                            icon: const Icon(Icons.notifications_outlined, size: 17),
                            label: const Text('Remind'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              widget.store.convertNoteToTask(live.id);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Converted note into Task')),
                              );
                            },
                            icon: const Icon(Icons.add_task_rounded, size: 17),
                            label: const Text('To Task'),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final allLabels = <String>{'All'};
    for (final n in widget.store.notes) {
      allLabels.addAll(n.labels);
    }

    final filtered = widget.store.notes.where((n) {
      if (_labelFilter != 'All' && !n.labels.contains(_labelFilter)) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.body.toLowerCase().contains(q) ||
          n.checklist.any((item) => item.text.toLowerCase().contains(q));
    }).toList();

    final pinned = filtered.where((n) => n.pinned).toList();
    final others = filtered.where((n) => !n.pinned).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search notes, checklists, or labels...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: allLabels.map((l) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(l, style: const TextStyle(fontSize: 12)),
                        selected: _labelFilter == l,
                        onSelected: (_) => setState(() => _labelFilter = l),
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              if (pinned.isNotEmpty) ...[
                Text(
                  'PINNED',
                  style: TextStyle(
                    color: c.inkFaint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                _buildGrid(pinned),
                const SizedBox(height: 18),
              ],

              if (others.isNotEmpty) ...[
                Text(
                  'OTHERS',
                  style: TextStyle(
                    color: c.inkFaint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                _buildGrid(others),
              ],

              if (filtered.isEmpty)
                SurfaceCard(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text('No notes match your search.', style: TextStyle(color: c.inkFaint)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(List<NoteItem> list) {
    final c = context.life;
    final isDark = context.isDarkMode;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: list.map((n) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final fullWidth = constraints.maxWidth;
            final cardWidth = fullWidth > 500 ? (fullWidth - 10) / 2 : fullWidth;
            return SizedBox(
              width: cardWidth,
              child: SurfaceCard(
                onTap: () => _openNoteSheet(n),
                color: c.noteTint(n.colorKey, isDark),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(color: c.ink, fontSize: 14.5, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (n.pinned)
                          Icon(Icons.push_pin_rounded, size: 15, color: c.amber),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (n.checklist.isNotEmpty)
                      ...n.checklist.take(4).map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Icon(
                                  item.checked
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded,
                                  size: 15,
                                  color: item.checked ? c.emerald : c.inkFaint,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.text,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: item.checked ? c.inkFaint : c.inkMuted,
                                      fontSize: 12.5,
                                      decoration: item.checked ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))
                    else if (n.body.isNotEmpty)
                      Text(
                        n.body,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.inkMuted, fontSize: 12.5, height: 1.4),
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ...n.labels.take(2).map((l) => StatusPill(label: l, color: c.slate)),
                        if (n.linkedTaskId != null)
                          StatusPill(label: 'Task', color: c.emerald, icon: Icons.link_rounded),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
