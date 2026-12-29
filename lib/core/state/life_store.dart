import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../seed/seed_data.dart';
import '../services/cloud_sync_service.dart';
import '../services/local_persistence.dart';

class DayBarMetric {
  const DayBarMetric({
    required this.label,
    required this.completed,
    required this.deferred,
  });
  final String label;
  final int completed;
  final int deferred;
}

class LifeStore extends ChangeNotifier {
  LifeStore({
    LocalPersistence? persistence,
    CloudSyncAdapter? syncAdapter,
  })  : _persistence = persistence ?? LocalPersistence(),
        _syncAdapter = syncAdapter ?? LocalOutboxSyncAdapter();

  final LocalPersistence _persistence;
  final CloudSyncAdapter _syncAdapter;

  bool initialized = false;
  bool isSyncing = false;
  SyncStatusSnapshot? lastSyncStatus;

  AppSettings settings = const AppSettings();
  List<Goal> goals = [];
  List<TaskItem> tasks = [];
  List<HabitItem> habits = [];
  List<NoteItem> notes = [];
  List<CalendarEventItem> events = [];
  List<ReminderItem> reminders = [];
  List<ActivityEvent> activities = [];
  List<SyncOutboxItem> outbox = [];

  int _seq = 100;
  String _nextId(String prefix) {
    _seq++;
    return '${prefix}_${DateTime.now().millisecondsSinceEpoch}_$_seq';
  }

  Future<void> init() async {
    final raw = await _persistence.readState();
    if (raw != null && raw.isNotEmpty) {
      try {
        _hydrateFromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _loadSeed();
      }
    } else {
      _loadSeed();
      await _persist();
    }
    lastSyncStatus = await _syncAdapter.status(outbox.length);
    initialized = true;
    notifyListeners();
  }

  void _loadSeed() {
    final seed = buildSeedData();
    goals = seed.goals;
    tasks = seed.tasks;
    habits = seed.habits;
    notes = seed.notes;
    events = seed.events;
    reminders = seed.reminders;
    activities = seed.activities;
    outbox = [];
  }

  Future<void> resetDemoData() async {
    _loadSeed();
    await _persist();
    lastSyncStatus = await _syncAdapter.status(outbox.length);
    notifyListeners();
  }

  void _hydrateFromJson(Map<String, dynamic> j) {
    settings = j['settings'] != null
        ? AppSettings.fromJson(j['settings'] as Map<String, dynamic>)
        : const AppSettings();
    goals = ((j['goals'] as List?) ?? [])
        .map((e) => Goal.fromJson(e as Map<String, dynamic>))
        .toList();
    tasks = ((j['tasks'] as List?) ?? [])
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
    habits = ((j['habits'] as List?) ?? [])
        .map((e) => HabitItem.fromJson(e as Map<String, dynamic>))
        .toList();
    notes = ((j['notes'] as List?) ?? [])
        .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
        .toList();
    events = ((j['events'] as List?) ?? [])
        .map((e) => CalendarEventItem.fromJson(e as Map<String, dynamic>))
        .toList();
    reminders = ((j['reminders'] as List?) ?? [])
        .map((e) => ReminderItem.fromJson(e as Map<String, dynamic>))
        .toList();
    activities = ((j['activities'] as List?) ?? [])
        .map((e) => ActivityEvent.fromJson(e as Map<String, dynamic>))
        .toList();
    outbox = ((j['outbox'] as List?) ?? [])
        .map((e) => SyncOutboxItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist() async {
    final payload = jsonEncode({
      'settings': settings.toJson(),
      'goals': goals.map((e) => e.toJson()).toList(),
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'habits': habits.map((e) => e.toJson()).toList(),
      'notes': notes.map((e) => e.toJson()).toList(),
      'events': events.map((e) => e.toJson()).toList(),
      'reminders': reminders.map((e) => e.toJson()).toList(),
      'activities': activities.map((e) => e.toJson()).toList(),
      'outbox': outbox.map((e) => e.toJson()).toList(),
    });
    await _persistence.writeState(payload);
  }

  void _enqueueOutbox(String entityType, String entityId, String action) {
    outbox.removeWhere((o) => o.entityType == entityType && o.entityId == entityId);
    outbox.add(SyncOutboxItem(
      id: _nextId('ob'),
      entityType: entityType,
      entityId: entityId,
      action: action,
      queuedAt: DateTime.now(),
    ));
  }

  void _logActivity(ActivityType type, String category, {int duration = 0, String label = ''}) {
    activities.insert(
      0,
      ActivityEvent(
        id: _nextId('act'),
        type: type,
        timestamp: DateTime.now(),
        category: category,
        durationMinutes: duration,
        label: label,
      ),
    );
  }

  void _commit() {
    _persist();
    notifyListeners();
  }

  // ── Settings & Sync ────────────────────────────────────────────────────────
  void updateSettings(AppSettings next) {
    settings = next;
    _commit();
  }

  void toggleDarkMode() => updateSettings(settings.copyWith(darkMode: !settings.darkMode));

  Future<SyncStatusSnapshot> triggerSync() async {
    isSyncing = true;
    notifyListeners();
    final snap = await _syncAdapter.pushOutbox(outbox);
    lastSyncStatus = snap;
    isSyncing = false;
    notifyListeners();
    return snap;
  }

  // ── Tasks ──────────────────────────────────────────────────────────────────
  void addTask({
    required String title,
    String description = '',
    String category = 'Work',
    String listName = 'Inbox',
    TaskPriority priority = TaskPriority.p2,
    RecurrenceKind recurrence = RecurrenceKind.none,
    DateTime? dueDate,
    DateTime? scheduledStart,
    int durationMinutes = 30,
    List<String> tags = const [],
    List<Subtask> subtasks = const [],
    String? goalId,
  }) {
    final id = _nextId('t');
    tasks.insert(
      0,
      TaskItem(
        id: id,
        title: title,
        description: description,
        category: category,
        listName: listName,
        priority: priority,
        recurrence: recurrence,
        dueDate: dueDate ?? DateTime.now(),
        scheduledStart: scheduledStart,
        durationMinutes: durationMinutes,
        tags: tags,
        subtasks: subtasks,
        goalId: goalId,
        syncState: SyncState.pendingPush,
        updatedAt: DateTime.now(),
      ),
    );
    _enqueueOutbox('task', id, 'upsert');
    _commit();
  }

  void toggleTaskComplete(String taskId) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;
    final t = tasks[idx];
    final nextDone = !t.isCompleted;
    tasks[idx] = t.copyWith(
      status: nextDone ? TaskStatus.completed : TaskStatus.notStarted,
      completedAt: nextDone ? DateTime.now() : null,
      updatedAt: DateTime.now(),
      syncState: SyncState.pendingPush,
    );
    if (nextDone) {
      _logActivity(
        ActivityType.taskCompleted,
        t.category,
        duration: t.durationMinutes,
        label: t.title,
      );
      _nudgeGoalProgress(t.goalId, 0.04);
    }
    _enqueueOutbox('task', taskId, 'upsert');
    _commit();
  }

  void updateTaskStatus(String taskId, TaskStatus status) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;
    final t = tasks[idx];
    tasks[idx] = t.copyWith(
      status: status,
      completedAt: status == TaskStatus.completed ? DateTime.now() : t.completedAt,
      updatedAt: DateTime.now(),
      syncState: SyncState.pendingPush,
    );
    if (status == TaskStatus.completed) {
      _logActivity(ActivityType.taskCompleted, t.category, duration: t.durationMinutes, label: t.title);
    }
    _enqueueOutbox('task', taskId, 'upsert');
    _commit();
  }

  void deferTask(String taskId, {String reason = 'Rescheduled to tomorrow', int days = 1}) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;
    final t = tasks[idx];
    final base = t.dueDate ?? DateTime.now();
    tasks[idx] = t.copyWith(
      status: TaskStatus.deferred,
      dueDate: base.add(Duration(days: days)),
      deferCount: t.deferCount + 1,
      lastDeferReason: reason,
      updatedAt: DateTime.now(),
      syncState: SyncState.pendingPush,
    );
    _logActivity(ActivityType.taskDeferred, t.category, label: t.title);
    _enqueueOutbox('task', taskId, 'upsert');
    _commit();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;
    final t = tasks[idx];
    final updated = t.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
        .toList();
    tasks[idx] = t.copyWith(subtasks: updated, updatedAt: DateTime.now(), syncState: SyncState.pendingPush);
    _enqueueOutbox('task', taskId, 'upsert');
    _commit();
  }

  void deleteTask(String taskId) {
    tasks.removeWhere((t) => t.id == taskId);
    _enqueueOutbox('task', taskId, 'delete');
    _commit();
  }

  void timeBlockTaskToCalendar(String taskId, DateTime start) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) return;
    final t = tasks[idx];
    tasks[idx] = t.copyWith(scheduledStart: start, syncState: SyncState.pendingPush);
    addEvent(
      title: t.title,
      start: start,
      end: start.add(Duration(minutes: t.durationMinutes)),
      category: t.category,
      notes: t.description,
      linkedTaskId: t.id,
    );
  }

  // ── Habits ─────────────────────────────────────────────────────────────────
  void addHabit({
    required String title,
    String category = 'Health',
    HabitKind kind = HabitKind.build,
    int targetPerWeek = 7,
    String preferredTime = '08:00',
    String stackCue = '',
  }) {
    final id = _nextId('h');
    habits.insert(
      0,
      HabitItem(
        id: id,
        title: title,
        category: category,
        kind: kind,
        targetPerWeek: targetPerWeek,
        preferredTime: preferredTime,
        stackCue: stackCue,
        syncState: SyncState.pendingPush,
      ),
    );
    _enqueueOutbox('habit', id, 'upsert');
    _commit();
  }

  void toggleHabitForDay(String habitId, [DateTime? day]) {
    final idx = habits.indexWhere((h) => h.id == habitId);
    if (idx < 0) return;
    final h = habits[idx];
    final target = day ?? DateTime.now();
    final key = dateKey(target);
    final next = Set<String>.from(h.completedDates);
    final adding = !next.contains(key);
    if (adding) {
      next.add(key);
      _logActivity(ActivityType.habitDone, h.category, duration: 20, label: h.title);
      _nudgeGoalProgress(h.goalId, 0.02);
    } else {
      next.remove(key);
    }
    habits[idx] = h.copyWith(completedDates: next, syncState: SyncState.pendingPush);
    _enqueueOutbox('habit', habitId, 'upsert');
    _commit();
  }

  void addFreezeDay(String habitId, [DateTime? day]) {
    final idx = habits.indexWhere((h) => h.id == habitId);
    if (idx < 0) return;
    final h = habits[idx];
    final key = dateKey(day ?? DateTime.now());
    final next = Set<String>.from(h.freezeDates)..add(key);
    habits[idx] = h.copyWith(freezeDates: next, syncState: SyncState.pendingPush);
    _enqueueOutbox('habit', habitId, 'upsert');
    _commit();
  }

  void deleteHabit(String habitId) {
    habits.removeWhere((h) => h.id == habitId);
    _enqueueOutbox('habit', habitId, 'delete');
    _commit();
  }

  // ── Notes ──────────────────────────────────────────────────────────────────
  void addNote({
    required String title,
    String body = '',
    List<ChecklistItem> checklist = const [],
    bool pinned = false,
    String colorKey = 'default',
    List<String> labels = const [],
    bool isLongForm = false,
  }) {
    final id = _nextId('n');
    notes.insert(
      0,
      NoteItem(
        id: id,
        title: title,
        body: body,
        checklist: checklist,
        pinned: pinned,
        colorKey: colorKey,
        labels: labels,
        isLongForm: isLongForm,
        updatedAt: DateTime.now(),
        syncState: SyncState.pendingPush,
      ),
    );
    _enqueueOutbox('note', id, 'upsert');
    _commit();
  }

  void updateNote(NoteItem updated) {
    final idx = notes.indexWhere((n) => n.id == updated.id);
    if (idx < 0) return;
    notes[idx] = updated.copyWith(updatedAt: DateTime.now(), syncState: SyncState.pendingPush);
    _enqueueOutbox('note', updated.id, 'upsert');
    _commit();
  }

  void toggleNotePin(String noteId) {
    final idx = notes.indexWhere((n) => n.id == noteId);
    if (idx < 0) return;
    notes[idx] = notes[idx].copyWith(
      pinned: !notes[idx].pinned,
      updatedAt: DateTime.now(),
      syncState: SyncState.pendingPush,
    );
    _enqueueOutbox('note', noteId, 'upsert');
    _commit();
  }

  void toggleNoteChecklistItem(String noteId, String itemId) {
    final idx = notes.indexWhere((n) => n.id == noteId);
    if (idx < 0) return;
    final n = notes[idx];
    final next = n.checklist
        .map((c) => c.id == itemId ? c.copyWith(checked: !c.checked) : c)
        .toList();
    notes[idx] = n.copyWith(checklist: next, updatedAt: DateTime.now(), syncState: SyncState.pendingPush);
    _enqueueOutbox('note', noteId, 'upsert');
    _commit();
  }

  void convertNoteToTask(String noteId) {
    final idx = notes.indexWhere((n) => n.id == noteId);
    if (idx < 0) return;
    final n = notes[idx];
    final bodyPreview = n.body.isNotEmpty
        ? n.body
        : n.checklist.map((c) => '${c.checked ? "[x]" : "[ ]"} ${c.text}').join('\n');
    addTask(
      title: n.title,
      description: bodyPreview,
      category: n.labels.contains('Health')
          ? 'Health'
          : n.labels.contains('Learning')
              ? 'Learning'
              : 'Personal',
      listName: 'From Notes',
      tags: n.labels,
      dueDate: DateTime.now(),
    );
    final newTaskId = tasks.first.id;
    notes[idx] = n.copyWith(linkedTaskId: newTaskId, updatedAt: DateTime.now());
    _logActivity(ActivityType.noteConverted, 'Personal', label: n.title);
    _commit();
  }

  void deleteNote(String noteId) {
    notes.removeWhere((n) => n.id == noteId);
    _enqueueOutbox('note', noteId, 'delete');
    _commit();
  }

  int importKeepTakeoutSample() {
    final sample = <Map<String, dynamic>>[
      {
        'title': 'Q1 Career Reflection',
        'textContent': 'Focus on shipping end-to-end systems and mentoring juniors.',
        'color': 'BLUE',
        'isPinned': false,
        'labels': [
          {'name': 'Career'},
          {'name': 'Keep Import'},
        ],
      },
      {
        'title': 'Weekend Errands (Keep)',
        'color': 'YELLOW',
        'isPinned': false,
        'listContent': [
          {'text': 'Drop off dry cleaning', 'isChecked': false},
          {'text': 'Pick up coffee filters', 'isChecked': true},
        ],
        'labels': [
          {'name': 'Errands'},
          {'name': 'Keep Import'},
        ],
      },
    ];
    final imported = parseKeepTakeoutNotes(sample);
    notes.insertAll(0, imported);
    for (final n in imported) {
      _enqueueOutbox('note', n.id, 'upsert');
    }
    _commit();
    return imported.length;
  }

  // ── Calendar Events ────────────────────────────────────────────────────────
  void addEvent({
    required String title,
    required DateTime start,
    required DateTime end,
    String category = 'Work',
    String location = '',
    String notes = '',
    RecurrenceKind recurrence = RecurrenceKind.none,
    String? linkedTaskId,
  }) {
    final id = _nextId('e');
    events.add(CalendarEventItem(
      id: id,
      title: title,
      start: start,
      end: end,
      category: category,
      location: location,
      notes: notes,
      recurrence: recurrence,
      linkedTaskId: linkedTaskId,
      syncState: SyncState.pendingPush,
    ));
    events.sort((a, b) => a.start.compareTo(b.start));
    _enqueueOutbox('event', id, 'upsert');
    _commit();
  }

  void deleteEvent(String eventId) {
    events.removeWhere((e) => e.id == eventId);
    _enqueueOutbox('event', eventId, 'delete');
    _commit();
  }

  // ── Reminders ──────────────────────────────────────────────────────────────
  void addReminder({
    required String title,
    required DateTime fireAt,
    String category = 'Personal',
    RecurrenceKind recurrence = RecurrenceKind.none,
    String? linkedType,
    String? linkedId,
  }) {
    final id = _nextId('r');
    reminders.add(ReminderItem(
      id: id,
      title: title,
      fireAt: fireAt,
      category: category,
      recurrence: recurrence,
      linkedType: linkedType,
      linkedId: linkedId,
    ));
    reminders.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    _enqueueOutbox('reminder', id, 'upsert');
    _commit();
  }

  void completeReminder(String reminderId) {
    final idx = reminders.indexWhere((r) => r.id == reminderId);
    if (idx < 0) return;
    final r = reminders[idx];
    reminders[idx] = r.copyWith(done: true);
    _logActivity(ActivityType.reminderCompleted, r.category, label: r.title);
    _commit();
  }

  void snoozeReminder(String reminderId, Duration by) {
    final idx = reminders.indexWhere((r) => r.id == reminderId);
    if (idx < 0) return;
    final r = reminders[idx];
    reminders[idx] = r.copyWith(
      fireAt: DateTime.now().add(by),
      snoozedCount: r.snoozedCount + 1,
    );
    _logActivity(ActivityType.reminderSnoozed, r.category, label: r.title);
    _commit();
  }

  void _nudgeGoalProgress(String? goalId, double delta) {
    if (goalId == null) return;
    final idx = goals.indexWhere((g) => g.id == goalId);
    if (idx < 0) return;
    goals[idx] = goals[idx].copyWith(progress: goals[idx].progress + delta);
  }

  // ── Computed Metrics & Analytics ───────────────────────────────────────────
  List<TaskItem> get todayTasks {
    final now = DateTime.now();
    return tasks
        .where((t) =>
            t.dueDate != null &&
            (isSameDay(t.dueDate!, now) || (t.isOverdue && !t.isCompleted)))
        .toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        if (a.isOverdue != b.isOverdue) return a.isOverdue ? -1 : 1;
        return a.priority.index.compareTo(b.priority.index);
      });
  }

  List<TaskItem> get overdueTasks => tasks.where((t) => t.isOverdue).toList();
  int get completedTodayCount =>
      tasks.where((t) => t.isCompleted && t.completedAt != null && isSameDay(t.completedAt!, DateTime.now())).length;

  double get todayTaskRatio {
    final list = todayTasks;
    if (list.isEmpty) return 0;
    return list.where((t) => t.isCompleted).length / list.length;
  }

  double get todayHabitRatio {
    if (habits.isEmpty) return 0;
    final now = DateTime.now();
    return habits.where((h) => h.isDoneOn(now)).length / habits.length;
  }

  double get dailyFocusScore =>
      ((todayTaskRatio * 0.5) + (todayHabitRatio * 0.5)).clamp(0.0, 1.0);

  int get bestCurrentStreak =>
      habits.isEmpty ? 0 : habits.map((h) => h.currentStreak()).reduce(math.max);

  List<ReminderItem> get activeReminders =>
      reminders.where((r) => !r.done).toList()..sort((a, b) => a.fireAt.compareTo(b.fireAt));

  List<CalendarEventItem> eventsOnDay(DateTime day) =>
      events.where((e) => isSameDay(e.start, day)).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Radar chart dimensions (0.0 - 1.0).
  Map<String, double> get radarDimensions {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 30));
    final recent = activities.where((a) => a.timestamp.isAfter(cutoff)).toList();

    double share(String cat) {
      final hits = recent.where((a) => a.category == cat && a.type == ActivityType.taskCompleted).length;
      return (hits / 28.0).clamp(0.25, 0.96);
    }

    final consistency = habits.isEmpty
        ? 0.5
        : habits.map((h) => h.completionRate(30)).reduce((a, b) => a + b) / habits.length;

    return {
      'Deep Work': share('Work'),
      'Health': share('Health'),
      'Learning': share('Learning'),
      'Personal': share('Personal'),
      'Consistency': consistency.clamp(0.2, 0.98),
      'Focus': (dailyFocusScore * 0.4 + 0.52).clamp(0.25, 0.96),
    };
  }

  /// Line chart points: current period vs previous period.
  (List<double>, List<double>) trendSeries(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final buckets = days <= 7 ? days : (days <= 30 ? 10 : 12);
    final bucketSize = (days / buckets).ceil();

    List<double> build(int offsetDays) {
      final pts = <double>[];
      for (var b = buckets - 1; b >= 0; b--) {
        final end = today.subtract(Duration(days: offsetDays + b * bucketSize));
        final start = end.subtract(Duration(days: bucketSize));
        final count = activities
            .where((a) =>
                (a.type == ActivityType.taskCompleted || a.type == ActivityType.habitDone) &&
                a.timestamp.isAfter(start) &&
                a.timestamp.isBefore(end.add(const Duration(days: 1))))
            .length;
        final maxExpected = bucketSize * 8.0;
        pts.add((count / maxExpected).clamp(0.18, 0.98));
      }
      return pts;
    }

    return (build(0), build(days));
  }

  List<DayBarMetric> get weeklyBarMetrics {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final out = <DayBarMetric>[];
    for (var i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final done = activities
          .where((a) => a.type == ActivityType.taskCompleted && isSameDay(a.timestamp, d))
          .length;
      final def = activities
          .where((a) => a.type == ActivityType.taskDeferred && isSameDay(a.timestamp, d))
          .length;
      out.add(DayBarMetric(label: names[d.weekday - 1], completed: done, deferred: def));
    }
    return out;
  }

  /// 12 weeks (84 days) of normalized activity intensity (0..4).
  List<int> get heatmap84Days {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final out = <int>[];
    for (var i = 83; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final score = activities
          .where((a) =>
              (a.type == ActivityType.taskCompleted || a.type == ActivityType.habitDone) &&
              isSameDay(a.timestamp, d))
          .length;
      if (score == 0) {
        out.add(0);
      } else if (score <= 3) {
        out.add(1);
      } else if (score <= 6) {
        out.add(2);
      } else if (score <= 9) {
        out.add(3);
      } else {
        out.add(4);
      }
    }
    return out;
  }

  Map<String, double> get categoryAllocation {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    final map = <String, double>{'Work': 0, 'Health': 0, 'Learning': 0, 'Personal': 0};
    for (final a in activities) {
      if (a.timestamp.isAfter(cutoff) && a.type == ActivityType.taskCompleted) {
        map[a.category] = (map[a.category] ?? 0) + (a.durationMinutes > 0 ? a.durationMinutes : 30);
      }
    }
    return map;
  }

  /// Stage 1 deterministic personalized insights derived live from store data.
  List<InsightItem> get insights {
    final list = <InsightItem>[];

    // 1. Peak productivity window
    final morning = activities
        .where((a) => a.type == ActivityType.taskCompleted && a.timestamp.hour < 12)
        .length;
    final afternoon = activities
        .where((a) => a.type == ActivityType.taskCompleted && a.timestamp.hour >= 12)
        .length;
    final total = math.max(1, morning + afternoon);
    final pct = ((morning / total) * 100).round();
    list.add(InsightItem(
      id: 'ins_peak',
      title: 'Peak Focus Window',
      summary: '$pct% of completed tasks happen before noon (Tue–Thu strongest).',
      accentKey: 'cobalt',
      metricBadge: '8:30–11:30 AM',
      recommendation: 'Protect morning calendar blocks for P1 deep work.',
    ));

    // 2. Postponement radar
    final postponed = tasks.where((t) => t.deferCount >= 3 && !t.isCompleted).toList();
    if (postponed.isNotEmpty) {
      final top = postponed.first;
      list.add(InsightItem(
        id: 'ins_defer',
        title: 'Postponement Radar',
        summary: '"${top.title}" has been deferred ${top.deferCount} times.',
        accentKey: 'amber',
        metricBadge: '${postponed.length} flagged',
        recommendation: 'Break into a 15-min starter subtask or schedule a fixed slot.',
      ));
    }

    // 3. Habit momentum / drop-off detector
    if (habits.isNotEmpty) {
      final sorted = [...habits]..sort((a, b) => b.currentStreak().compareTo(a.currentStreak()));
      final best = sorted.first;
      list.add(InsightItem(
        id: 'ins_habit',
        title: 'Strongest Habit Anchor',
        summary: '${best.title} leads with a ${best.currentStreak()}-day streak.',
        accentKey: 'emerald',
        metricBadge: '${(best.completionRate(30) * 100).round()}% / 30d',
        recommendation: 'Stack a new afternoon or evening habit right after this cue.',
      ));

      final weakest = sorted.last;
      if (weakest.id != best.id) {
        list.add(InsightItem(
          id: 'ins_weak',
          title: 'Attention Needed',
          summary: '${weakest.title} is at ${(weakest.completionRate(14) * 100).round()}% over 14 days.',
          accentKey: 'coral',
          metricBadge: 'Drop-off watch',
          recommendation: 'Lower daily friction or adjust the reminder time earlier.',
        ));
      }
    }

    return list;
  }
}
