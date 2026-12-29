enum TaskStatus { notStarted, inProgress, completed, deferred }

enum TaskPriority { p1, p2, p3, p4 }

enum RecurrenceKind { none, daily, weekdays, weekly, monthly, custom }

enum HabitKind { build, reduce }

enum SyncState { synced, pendingPush, conflict, localOnly }

enum ActivityType {
  taskCompleted,
  taskDeferred,
  habitDone,
  habitMissed,
  eventAttended,
  noteConverted,
  reminderSnoozed,
  reminderCompleted,
}

String dateKey(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '${dt.year}-$m-$d';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

String formatTime(DateTime dt) {
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final m = dt.minute.toString().padLeft(2, '0');
  final suffix = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $suffix';
}

String formatShortDate(DateTime dt) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[dt.month - 1]} ${dt.day}';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class Subtask {
  const Subtask({required this.id, required this.title, this.done = false});
  final String id;
  final String title;
  final bool done;

  Subtask copyWith({String? title, bool? done}) =>
      Subtask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
  factory Subtask.fromJson(Map<String, dynamic> j) =>
      Subtask(id: j['id'] as String, title: j['title'] as String, done: j['done'] as bool? ?? false);
}

class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.category,
    required this.targetLabel,
    required this.progress,
    this.targetDate,
  });
  final String id;
  final String title;
  final String category;
  final String targetLabel;
  final double progress; // 0.0 - 1.0
  final DateTime? targetDate;

  Goal copyWith({String? title, double? progress, String? targetLabel}) => Goal(
        id: id,
        title: title ?? this.title,
        category: category,
        targetLabel: targetLabel ?? this.targetLabel,
        progress: (progress ?? this.progress).clamp(0.0, 1.0),
        targetDate: targetDate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'targetLabel': targetLabel,
        'progress': progress,
        'targetDate': targetDate?.toIso8601String(),
      };
  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        title: j['title'] as String,
        category: j['category'] as String,
        targetLabel: j['targetLabel'] as String,
        progress: (j['progress'] as num).toDouble(),
        targetDate: j['targetDate'] != null ? DateTime.parse(j['targetDate'] as String) : null,
      );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'Work',
    this.listName = 'Inbox',
    this.tags = const [],
    this.priority = TaskPriority.p2,
    this.status = TaskStatus.notStarted,
    this.recurrence = RecurrenceKind.none,
    this.dueDate,
    this.scheduledStart,
    this.durationMinutes = 30,
    this.subtasks = const [],
    this.deferCount = 0,
    this.lastDeferReason,
    this.goalId,
    this.linkedNoteIds = const [],
    this.reminderAt,
    this.syncState = SyncState.synced,
    this.updatedAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String listName;
  final List<String> tags;
  final TaskPriority priority;
  final TaskStatus status;
  final RecurrenceKind recurrence;
  final DateTime? dueDate;
  final DateTime? scheduledStart;
  final int durationMinutes;
  final List<Subtask> subtasks;
  final int deferCount;
  final String? lastDeferReason;
  final String? goalId;
  final List<String> linkedNoteIds;
  final DateTime? reminderAt;
  final SyncState syncState;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  bool get isCompleted => status == TaskStatus.completed;
  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return dueDate!.isBefore(todayStart);
  }

  double get subtaskProgress {
    if (subtasks.isEmpty) return isCompleted ? 1 : 0;
    return subtasks.where((s) => s.done).length / subtasks.length;
  }

  TaskItem copyWith({
    String? title,
    String? description,
    String? category,
    String? listName,
    List<String>? tags,
    TaskPriority? priority,
    TaskStatus? status,
    RecurrenceKind? recurrence,
    DateTime? dueDate,
    DateTime? scheduledStart,
    int? durationMinutes,
    List<Subtask>? subtasks,
    int? deferCount,
    String? lastDeferReason,
    String? goalId,
    List<String>? linkedNoteIds,
    DateTime? reminderAt,
    SyncState? syncState,
    DateTime? updatedAt,
    DateTime? completedAt,
  }) =>
      TaskItem(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        category: category ?? this.category,
        listName: listName ?? this.listName,
        tags: tags ?? this.tags,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        recurrence: recurrence ?? this.recurrence,
        dueDate: dueDate ?? this.dueDate,
        scheduledStart: scheduledStart ?? this.scheduledStart,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        subtasks: subtasks ?? this.subtasks,
        deferCount: deferCount ?? this.deferCount,
        lastDeferReason: lastDeferReason ?? this.lastDeferReason,
        goalId: goalId ?? this.goalId,
        linkedNoteIds: linkedNoteIds ?? this.linkedNoteIds,
        reminderAt: reminderAt ?? this.reminderAt,
        syncState: syncState ?? this.syncState,
        updatedAt: updatedAt ?? this.updatedAt,
        completedAt: completedAt ?? this.completedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'listName': listName,
        'tags': tags,
        'priority': priority.name,
        'status': status.name,
        'recurrence': recurrence.name,
        'dueDate': dueDate?.toIso8601String(),
        'scheduledStart': scheduledStart?.toIso8601String(),
        'durationMinutes': durationMinutes,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'deferCount': deferCount,
        'lastDeferReason': lastDeferReason,
        'goalId': goalId,
        'linkedNoteIds': linkedNoteIds,
        'reminderAt': reminderAt?.toIso8601String(),
        'syncState': syncState.name,
        'updatedAt': updatedAt?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String? ?? '',
        category: j['category'] as String? ?? 'Work',
        listName: j['listName'] as String? ?? 'Inbox',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        priority: TaskPriority.values.byName(j['priority'] as String? ?? 'p2'),
        status: TaskStatus.values.byName(j['status'] as String? ?? 'notStarted'),
        recurrence: RecurrenceKind.values.byName(j['recurrence'] as String? ?? 'none'),
        dueDate: j['dueDate'] != null ? DateTime.parse(j['dueDate'] as String) : null,
        scheduledStart:
            j['scheduledStart'] != null ? DateTime.parse(j['scheduledStart'] as String) : null,
        durationMinutes: j['durationMinutes'] as int? ?? 30,
        subtasks: ((j['subtasks'] as List?) ?? [])
            .map((e) => Subtask.fromJson(e as Map<String, dynamic>))
            .toList(),
        deferCount: j['deferCount'] as int? ?? 0,
        lastDeferReason: j['lastDeferReason'] as String?,
        goalId: j['goalId'] as String?,
        linkedNoteIds: (j['linkedNoteIds'] as List?)?.cast<String>() ?? const [],
        reminderAt: j['reminderAt'] != null ? DateTime.parse(j['reminderAt'] as String) : null,
        syncState: SyncState.values.byName(j['syncState'] as String? ?? 'synced'),
        updatedAt: j['updatedAt'] != null ? DateTime.parse(j['updatedAt'] as String) : null,
        completedAt: j['completedAt'] != null ? DateTime.parse(j['completedAt'] as String) : null,
      );
}

class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    required this.category,
    this.kind = HabitKind.build,
    this.targetPerWeek = 7,
    this.preferredTime = '07:30',
    this.stackCue = '',
    this.completedDates = const {},
    this.freezeDates = const {},
    this.goalId,
    this.syncState = SyncState.synced,
  });

  final String id;
  final String title;
  final String category;
  final HabitKind kind;
  final int targetPerWeek;
  final String preferredTime;
  final String stackCue;
  final Set<String> completedDates; // YYYY-MM-DD
  final Set<String> freezeDates;
  final String? goalId;
  final SyncState syncState;

  bool isDoneOn(DateTime dt) => completedDates.contains(dateKey(dt));

  int currentStreak([DateTime? ref]) {
    final now = ref ?? DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!completedDates.contains(dateKey(cursor)) && !freezeDates.contains(dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    for (var i = 0; i < 365; i++) {
      final k = dateKey(cursor);
      if (completedDates.contains(k)) {
        streak++;
      } else if (!freezeDates.contains(k)) {
        break;
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double completionRate(int days, [DateTime? ref]) {
    final now = ref ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var hits = 0;
    for (var i = 0; i < days; i++) {
      final k = dateKey(today.subtract(Duration(days: i)));
      if (completedDates.contains(k)) hits++;
    }
    final expected = (days * (targetPerWeek / 7.0)).clamp(1.0, days.toDouble());
    return (hits / expected).clamp(0.0, 1.0);
  }

  HabitItem copyWith({
    String? title,
    String? category,
    HabitKind? kind,
    int? targetPerWeek,
    String? preferredTime,
    String? stackCue,
    Set<String>? completedDates,
    Set<String>? freezeDates,
    SyncState? syncState,
  }) =>
      HabitItem(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        kind: kind ?? this.kind,
        targetPerWeek: targetPerWeek ?? this.targetPerWeek,
        preferredTime: preferredTime ?? this.preferredTime,
        stackCue: stackCue ?? this.stackCue,
        completedDates: completedDates ?? this.completedDates,
        freezeDates: freezeDates ?? this.freezeDates,
        goalId: goalId,
        syncState: syncState ?? this.syncState,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'kind': kind.name,
        'targetPerWeek': targetPerWeek,
        'preferredTime': preferredTime,
        'stackCue': stackCue,
        'completedDates': completedDates.toList(),
        'freezeDates': freezeDates.toList(),
        'goalId': goalId,
        'syncState': syncState.name,
      };

  factory HabitItem.fromJson(Map<String, dynamic> j) => HabitItem(
        id: j['id'] as String,
        title: j['title'] as String,
        category: j['category'] as String,
        kind: HabitKind.values.byName(j['kind'] as String? ?? 'build'),
        targetPerWeek: j['targetPerWeek'] as int? ?? 7,
        preferredTime: j['preferredTime'] as String? ?? '07:30',
        stackCue: j['stackCue'] as String? ?? '',
        completedDates: ((j['completedDates'] as List?) ?? []).cast<String>().toSet(),
        freezeDates: ((j['freezeDates'] as List?) ?? []).cast<String>().toSet(),
        goalId: j['goalId'] as String?,
        syncState: SyncState.values.byName(j['syncState'] as String? ?? 'synced'),
      );
}

class ChecklistItem {
  const ChecklistItem({required this.id, required this.text, this.checked = false});
  final String id;
  final String text;
  final bool checked;

  ChecklistItem copyWith({String? text, bool? checked}) =>
      ChecklistItem(id: id, text: text ?? this.text, checked: checked ?? this.checked);

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'checked': checked};
  factory ChecklistItem.fromJson(Map<String, dynamic> j) =>
      ChecklistItem(id: j['id'] as String, text: j['text'] as String, checked: j['checked'] as bool? ?? false);
}

class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    this.body = '',
    this.checklist = const [],
    this.pinned = false,
    this.colorKey = 'default',
    this.labels = const [],
    this.linkedTaskId,
    this.linkedHabitId,
    this.isLongForm = false,
    required this.updatedAt,
    this.syncState = SyncState.synced,
  });

  final String id;
  final String title;
  final String body;
  final List<ChecklistItem> checklist;
  final bool pinned;
  final String colorKey; // default | emerald | cobalt | amber | coral | teal
  final List<String> labels;
  final String? linkedTaskId;
  final String? linkedHabitId;
  final bool isLongForm;
  final DateTime updatedAt;
  final SyncState syncState;

  NoteItem copyWith({
    String? title,
    String? body,
    List<ChecklistItem>? checklist,
    bool? pinned,
    String? colorKey,
    List<String>? labels,
    String? linkedTaskId,
    String? linkedHabitId,
    bool? isLongForm,
    DateTime? updatedAt,
    SyncState? syncState,
  }) =>
      NoteItem(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        checklist: checklist ?? this.checklist,
        pinned: pinned ?? this.pinned,
        colorKey: colorKey ?? this.colorKey,
        labels: labels ?? this.labels,
        linkedTaskId: linkedTaskId ?? this.linkedTaskId,
        linkedHabitId: linkedHabitId ?? this.linkedHabitId,
        isLongForm: isLongForm ?? this.isLongForm,
        updatedAt: updatedAt ?? this.updatedAt,
        syncState: syncState ?? this.syncState,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'checklist': checklist.map((c) => c.toJson()).toList(),
        'pinned': pinned,
        'colorKey': colorKey,
        'labels': labels,
        'linkedTaskId': linkedTaskId,
        'linkedHabitId': linkedHabitId,
        'isLongForm': isLongForm,
        'updatedAt': updatedAt.toIso8601String(),
        'syncState': syncState.name,
      };

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String? ?? '',
        checklist: ((j['checklist'] as List?) ?? [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        pinned: j['pinned'] as bool? ?? false,
        colorKey: j['colorKey'] as String? ?? 'default',
        labels: (j['labels'] as List?)?.cast<String>() ?? const [],
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedHabitId: j['linkedHabitId'] as String?,
        isLongForm: j['isLongForm'] as bool? ?? false,
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        syncState: SyncState.values.byName(j['syncState'] as String? ?? 'synced'),
      );
}

class CalendarEventItem {
  const CalendarEventItem({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.category = 'Work',
    this.location = '',
    this.notes = '',
    this.recurrence = RecurrenceKind.none,
    this.source = 'LifeOS',
    this.linkedTaskId,
    this.syncState = SyncState.synced,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String category;
  final String location;
  final String notes;
  final RecurrenceKind recurrence;
  final String source; // LifeOS | Google Calendar
  final String? linkedTaskId;
  final SyncState syncState;

  int get durationMinutes => end.difference(start).inMinutes.clamp(15, 720);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'category': category,
        'location': location,
        'notes': notes,
        'recurrence': recurrence.name,
        'source': source,
        'linkedTaskId': linkedTaskId,
        'syncState': syncState.name,
      };

  factory CalendarEventItem.fromJson(Map<String, dynamic> j) => CalendarEventItem(
        id: j['id'] as String,
        title: j['title'] as String,
        start: DateTime.parse(j['start'] as String),
        end: DateTime.parse(j['end'] as String),
        category: j['category'] as String? ?? 'Work',
        location: j['location'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        recurrence: RecurrenceKind.values.byName(j['recurrence'] as String? ?? 'none'),
        source: j['source'] as String? ?? 'LifeOS',
        linkedTaskId: j['linkedTaskId'] as String?,
        syncState: SyncState.values.byName(j['syncState'] as String? ?? 'synced'),
      );
}

class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.fireAt,
    this.category = 'Personal',
    this.recurrence = RecurrenceKind.none,
    this.done = false,
    this.snoozedCount = 0,
    this.linkedType, // task | habit | event | note
    this.linkedId,
  });

  final String id;
  final String title;
  final DateTime fireAt;
  final String category;
  final RecurrenceKind recurrence;
  final bool done;
  final int snoozedCount;
  final String? linkedType;
  final String? linkedId;

  ReminderItem copyWith({DateTime? fireAt, bool? done, int? snoozedCount}) => ReminderItem(
        id: id,
        title: title,
        fireAt: fireAt ?? this.fireAt,
        category: category,
        recurrence: recurrence,
        done: done ?? this.done,
        snoozedCount: snoozedCount ?? this.snoozedCount,
        linkedType: linkedType,
        linkedId: linkedId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fireAt': fireAt.toIso8601String(),
        'category': category,
        'recurrence': recurrence.name,
        'done': done,
        'snoozedCount': snoozedCount,
        'linkedType': linkedType,
        'linkedId': linkedId,
      };

  factory ReminderItem.fromJson(Map<String, dynamic> j) => ReminderItem(
        id: j['id'] as String,
        title: j['title'] as String,
        fireAt: DateTime.parse(j['fireAt'] as String),
        category: j['category'] as String? ?? 'Personal',
        recurrence: RecurrenceKind.values.byName(j['recurrence'] as String? ?? 'none'),
        done: j['done'] as bool? ?? false,
        snoozedCount: j['snoozedCount'] as int? ?? 0,
        linkedType: j['linkedType'] as String?,
        linkedId: j['linkedId'] as String?,
      );
}

class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.category,
    this.durationMinutes = 0,
    this.label = '',
  });

  final String id;
  final ActivityType type;
  final DateTime timestamp;
  final String category;
  final int durationMinutes;
  final String label;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
        'category': category,
        'durationMinutes': durationMinutes,
        'label': label,
      };

  factory ActivityEvent.fromJson(Map<String, dynamic> j) => ActivityEvent(
        id: j['id'] as String,
        type: ActivityType.values.byName(j['type'] as String),
        timestamp: DateTime.parse(j['timestamp'] as String),
        category: j['category'] as String,
        durationMinutes: j['durationMinutes'] as int? ?? 0,
        label: j['label'] as String? ?? '',
      );
}

class SyncOutboxItem {
  const SyncOutboxItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.queuedAt,
  });

  final String id;
  final String entityType; // task | habit | note | event | reminder
  final String entityId;
  final String action; // upsert | delete
  final DateTime queuedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'entityType': entityType,
        'entityId': entityId,
        'action': action,
        'queuedAt': queuedAt.toIso8601String(),
      };

  factory SyncOutboxItem.fromJson(Map<String, dynamic> j) => SyncOutboxItem(
        id: j['id'] as String,
        entityType: j['entityType'] as String,
        entityId: j['entityId'] as String,
        action: j['action'] as String,
        queuedAt: DateTime.parse(j['queuedAt'] as String),
      );
}

class InsightItem {
  const InsightItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.accentKey,
    required this.metricBadge,
    required this.recommendation,
  });

  final String id;
  final String title;
  final String summary;
  final String accentKey; // emerald | cobalt | amber | coral | teal
  final String metricBadge;
  final String recommendation;
}

class AppSettings {
  const AppSettings({
    this.darkMode = true,
    this.userName = 'Aru',
    this.dailyFocusTargetMinutes = 240,
    this.quietHoursStart = '22:30',
    this.quietHoursEnd = '07:00',
    this.googleCalendarConnected = false,
    this.googleTasksConnected = false,
    this.cloudSyncEnabled = true,
    this.smartRemindersEnabled = true,
  });

  final bool darkMode;
  final String userName;
  final int dailyFocusTargetMinutes;
  final String quietHoursStart;
  final String quietHoursEnd;
  final bool googleCalendarConnected;
  final bool googleTasksConnected;
  final bool cloudSyncEnabled;
  final bool smartRemindersEnabled;

  AppSettings copyWith({
    bool? darkMode,
    String? userName,
    int? dailyFocusTargetMinutes,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? googleCalendarConnected,
    bool? googleTasksConnected,
    bool? cloudSyncEnabled,
    bool? smartRemindersEnabled,
  }) =>
      AppSettings(
        darkMode: darkMode ?? this.darkMode,
        userName: userName ?? this.userName,
        dailyFocusTargetMinutes: dailyFocusTargetMinutes ?? this.dailyFocusTargetMinutes,
        quietHoursStart: quietHoursStart ?? this.quietHoursStart,
        quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
        googleCalendarConnected: googleCalendarConnected ?? this.googleCalendarConnected,
        googleTasksConnected: googleTasksConnected ?? this.googleTasksConnected,
        cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
        smartRemindersEnabled: smartRemindersEnabled ?? this.smartRemindersEnabled,
      );

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'userName': userName,
        'dailyFocusTargetMinutes': dailyFocusTargetMinutes,
        'quietHoursStart': quietHoursStart,
        'quietHoursEnd': quietHoursEnd,
        'googleCalendarConnected': googleCalendarConnected,
        'googleTasksConnected': googleTasksConnected,
        'cloudSyncEnabled': cloudSyncEnabled,
        'smartRemindersEnabled': smartRemindersEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        darkMode: j['darkMode'] as bool? ?? true,
        userName: j['userName'] as String? ?? 'Aru',
        dailyFocusTargetMinutes: j['dailyFocusTargetMinutes'] as int? ?? 240,
        quietHoursStart: j['quietHoursStart'] as String? ?? '22:30',
        quietHoursEnd: j['quietHoursEnd'] as String? ?? '07:00',
        googleCalendarConnected: j['googleCalendarConnected'] as bool? ?? false,
        googleTasksConnected: j['googleTasksConnected'] as bool? ?? false,
        cloudSyncEnabled: j['cloudSyncEnabled'] as bool? ?? true,
        smartRemindersEnabled: j['smartRemindersEnabled'] as bool? ?? true,
      );
}
