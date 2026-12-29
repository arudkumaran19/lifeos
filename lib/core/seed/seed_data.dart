import 'dart:math' as math;

import '../models/models.dart';

class SeedBundle {
  const SeedBundle({
    required this.goals,
    required this.tasks,
    required this.habits,
    required this.notes,
    required this.events,
    required this.reminders,
    required this.activities,
  });

  final List<Goal> goals;
  final List<TaskItem> tasks;
  final List<HabitItem> habits;
  final List<NoteItem> notes;
  final List<CalendarEventItem> events;
  final List<ReminderItem> reminders;
  final List<ActivityEvent> activities;
}

SeedBundle buildSeedData() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final rng = math.Random(42);

  DateTime at(int dayOffset, int hour, [int minute = 0]) =>
      today.add(Duration(days: dayOffset, hours: hour, minutes: minute));

  final goals = <Goal>[
    Goal(
      id: 'g_ship',
      title: 'Ship LifeOS v1.0',
      category: 'Work',
      targetLabel: 'Phase 1–4 milestones',
      progress: 0.72,
      targetDate: today.add(const Duration(days: 28)),
    ),
    Goal(
      id: 'g_health',
      title: 'Run 120 km this quarter',
      category: 'Health',
      targetLabel: '86 / 120 km logged',
      progress: 0.71,
      targetDate: today.add(const Duration(days: 35)),
    ),
    Goal(
      id: 'g_learn',
      title: 'Finish System Design Book',
      category: 'Learning',
      targetLabel: 'Ch. 8 of 12',
      progress: 0.67,
      targetDate: today.add(const Duration(days: 20)),
    ),
    Goal(
      id: 'g_finance',
      title: 'Automate Q1 Savings Review',
      category: 'Personal',
      targetLabel: '3 / 5 actions done',
      progress: 0.60,
      targetDate: today.add(const Duration(days: 14)),
    ),
  ];

  // Generate 84 days (12 weeks) of realistic habit completion history.
  Set<String> habitHistory(double hitProbability, {int recentStreak = 0}) {
    final set = <String>{};
    for (var i = 0; i < 84; i++) {
      final d = today.subtract(Duration(days: i));
      if (i < recentStreak) {
        set.add(dateKey(d));
      } else if (rng.nextDouble() < hitProbability) {
        set.add(dateKey(d));
      }
    }
    return set;
  }

  final habits = <HabitItem>[
    HabitItem(
      id: 'h_deep',
      title: '90m Deep Work Block',
      category: 'Work',
      kind: HabitKind.build,
      targetPerWeek: 6,
      preferredTime: '08:30',
      stackCue: 'After morning espresso',
      completedDates: habitHistory(0.82, recentStreak: 11),
      goalId: 'g_ship',
    ),
    HabitItem(
      id: 'h_run',
      title: 'Morning Run / Mobility',
      category: 'Health',
      kind: HabitKind.build,
      targetPerWeek: 5,
      preferredTime: '06:45',
      stackCue: 'Put running shoes by bed',
      completedDates: habitHistory(0.76, recentStreak: 6),
      freezeDates: {dateKey(today.subtract(const Duration(days: 14)))},
      goalId: 'g_health',
    ),
    HabitItem(
      id: 'h_read',
      title: 'Read 30 Pages',
      category: 'Learning',
      kind: HabitKind.build,
      targetPerWeek: 7,
      preferredTime: '21:15',
      stackCue: 'After dimming desk lights',
      completedDates: habitHistory(0.85, recentStreak: 14),
      goalId: 'g_learn',
    ),
    HabitItem(
      id: 'h_water',
      title: 'Hydrate 2.5L Water',
      category: 'Health',
      kind: HabitKind.build,
      targetPerWeek: 7,
      preferredTime: '12:00',
      stackCue: 'Refill bottle before lunch',
      completedDates: habitHistory(0.78, recentStreak: 5),
    ),
    HabitItem(
      id: 'h_scroll',
      title: 'No Late-Night Scrolling',
      category: 'Personal',
      kind: HabitKind.reduce,
      targetPerWeek: 7,
      preferredTime: '22:30',
      stackCue: 'Charge phone outside reach',
      completedDates: habitHistory(0.62, recentStreak: 3),
    ),
    HabitItem(
      id: 'h_sugar',
      title: 'Zero Afternoon Sugar',
      category: 'Health',
      kind: HabitKind.reduce,
      targetPerWeek: 6,
      preferredTime: '15:30',
      stackCue: 'Swap for green tea or nuts',
      completedDates: habitHistory(0.68, recentStreak: 4),
    ),
  ];

  final tasks = <TaskItem>[
    TaskItem(
      id: 't_1',
      title: 'Finalize Firestore sync schema',
      description: 'Define conflict-resolution rules for TaskItem & CalendarEvent delta sync.',
      category: 'Work',
      listName: 'LifeOS Build',
      tags: ['architecture', 'sync'],
      priority: TaskPriority.p1,
      status: TaskStatus.inProgress,
      dueDate: at(0, 17, 0),
      scheduledStart: at(0, 10, 0),
      durationMinutes: 90,
      goalId: 'g_ship',
      linkedNoteIds: ['n_arch'],
      subtasks: const [
        Subtask(id: 'st_1', title: 'Document tombstone & ETag fields', done: true),
        Subtask(id: 'st_2', title: 'Map Google Tasks list IDs', done: true),
        Subtask(id: 'st_3', title: 'Write retry backoff contract', done: false),
      ],
      reminderAt: at(0, 9, 45),
    ),
    TaskItem(
      id: 't_2',
      title: 'Review Chapter 8: Distributed Consensus',
      description: 'Summarize Raft leader election trade-offs into structured notes.',
      category: 'Learning',
      listName: 'Study',
      tags: ['reading', 'systems'],
      priority: TaskPriority.p2,
      status: TaskStatus.notStarted,
      dueDate: at(0, 20, 0),
      scheduledStart: at(0, 18, 30),
      durationMinutes: 45,
      goalId: 'g_learn',
    ),
    TaskItem(
      id: 't_3',
      title: 'Submit monthly utility & internet bill',
      description: 'Verify auto-pay receipt and update budget sheet.',
      category: 'Personal',
      listName: 'Admin',
      tags: ['finance'],
      priority: TaskPriority.p1,
      status: TaskStatus.notStarted,
      dueDate: at(-1, 18, 0),
      deferCount: 3,
      lastDeferReason: 'Waiting on invoice PDF',
      goalId: 'g_finance',
    ),
    TaskItem(
      id: 't_4',
      title: 'Morning 5K tempo run',
      description: 'Steady negative splits around park loop.',
      category: 'Health',
      listName: 'Fitness',
      tags: ['cardio'],
      priority: TaskPriority.p2,
      status: TaskStatus.completed,
      recurrence: RecurrenceKind.weekdays,
      dueDate: at(0, 8, 0),
      completedAt: at(0, 7, 25),
      durationMinutes: 35,
      goalId: 'g_health',
    ),
    TaskItem(
      id: 't_5',
      title: 'Plan weekly sprint & block focus windows',
      description: 'Audit overdue tasks and protect 3 morning deep-work blocks.',
      category: 'Work',
      listName: 'Inbox',
      tags: ['planning'],
      priority: TaskPriority.p2,
      status: TaskStatus.completed,
      recurrence: RecurrenceKind.weekly,
      dueDate: at(0, 9, 0),
      completedAt: at(0, 8, 45),
      durationMinutes: 25,
    ),
    TaskItem(
      id: 't_6',
      title: 'Clean up garage workbench & donate cables',
      description: 'Box unused adapters and label storage bins.',
      category: 'Personal',
      listName: 'Home',
      tags: ['errands'],
      priority: TaskPriority.p4,
      status: TaskStatus.deferred,
      dueDate: at(2, 16, 0),
      deferCount: 4,
      lastDeferReason: 'Low energy after work',
    ),
    TaskItem(
      id: 't_7',
      title: 'Design habit freeze-day UX edge cases',
      description: 'Ensure streak math remains accurate across timezone shifts.',
      category: 'Work',
      listName: 'LifeOS Build',
      tags: ['ux', 'habits'],
      priority: TaskPriority.p2,
      status: TaskStatus.notStarted,
      dueDate: at(1, 15, 0),
      durationMinutes: 60,
      goalId: 'g_ship',
    ),
    TaskItem(
      id: 't_8',
      title: 'Grocery restock for high-protein meal prep',
      description: 'Eggs, Greek yogurt, spinach, oats, berries, salmon.',
      category: 'Health',
      listName: 'Home',
      tags: ['nutrition'],
      priority: TaskPriority.p3,
      status: TaskStatus.notStarted,
      dueDate: at(1, 19, 0),
      durationMinutes: 40,
    ),
  ];

  final notes = <NoteItem>[
    NoteItem(
      id: 'n_arch',
      title: 'Sync Engine Design Principles',
      body:
          '## Offline-First Contract\n- Local DB is always the source of truth.\n- Every mutation appends to `sync_outbox`.\n- Conflict handling: compare `updatedAt` and `etag`, surface prompt only on semantic overlap.\n- Keep Takeout importer maps `listContent` -> checklists.',
      pinned: true,
      colorKey: 'cobalt',
      labels: ['Architecture', 'LifeOS'],
      linkedTaskId: 't_1',
      isLongForm: true,
      updatedAt: at(0, 9, 10),
    ),
    NoteItem(
      id: 'n_groc',
      title: 'Weekly Meal Prep Checklist',
      checklist: const [
        ChecklistItem(id: 'c1', text: 'Organic eggs (12)', checked: true),
        ChecklistItem(id: 'c2', text: 'Greek yogurt (1kg)', checked: false),
        ChecklistItem(id: 'c3', text: 'Baby spinach & avocados', checked: false),
        ChecklistItem(id: 'c4', text: 'Rolled oats + chia seeds', checked: true),
        ChecklistItem(id: 'c5', text: 'Cold brew beans', checked: false),
      ],
      pinned: true,
      colorKey: 'emerald',
      labels: ['Health', 'Groceries'],
      updatedAt: at(0, 8, 5),
    ),
    NoteItem(
      id: 'n_book',
      title: 'System Design Takeaways',
      body:
          '1. Backpressure protects tail latency more reliably than scaling replicas.\n2. Prefer immutable event logs for analytics rollups.\n3. Separate read models from transactional write paths.',
      colorKey: 'teal',
      labels: ['Learning', 'Reading'],
      updatedAt: at(-1, 21, 30),
    ),
    NoteItem(
      id: 'n_ideas',
      title: 'Quick Ideas to Explore',
      checklist: const [
        ChecklistItem(id: 'c6', text: 'Add voice-to-task quick capture', checked: false),
        ChecklistItem(id: 'c7', text: 'Widget for Android home screen streaks', checked: false),
        ChecklistItem(id: 'c8', text: 'Sunday night automated weekly review', checked: false),
      ],
      colorKey: 'amber',
      labels: ['Ideas'],
      updatedAt: at(-2, 14, 20),
    ),
    NoteItem(
      id: 'n_reduce',
      title: 'Evening Wind-Down Protocol',
      body:
          'Trigger at 22:00: park phone on dresser, write 3-line daily reflection, read physical book for 25 min.',
      colorKey: 'coral',
      labels: ['Habits', 'Routine'],
      linkedHabitId: 'h_scroll',
      updatedAt: at(-3, 22, 10),
    ),
  ];

  final events = <CalendarEventItem>[
    CalendarEventItem(
      id: 'e_1',
      title: 'Morning Run & Mobility',
      start: at(0, 6, 45),
      end: at(0, 7, 30),
      category: 'Health',
      location: 'Park Loop',
      recurrence: RecurrenceKind.weekdays,
      source: 'LifeOS',
    ),
    CalendarEventItem(
      id: 'e_2',
      title: 'Deep Work: Sync Schema',
      start: at(0, 9, 30),
      end: at(0, 11, 30),
      category: 'Work',
      location: 'Desk Focus',
      notes: 'Linked to Firestore sync architecture task.',
      linkedTaskId: 't_1',
      source: 'LifeOS',
    ),
    CalendarEventItem(
      id: 'e_3',
      title: 'Product Architecture Sync',
      start: at(0, 13, 30),
      end: at(0, 14, 30),
      category: 'Work',
      location: 'Google Meet',
      source: 'Google Calendar',
    ),
    CalendarEventItem(
      id: 'e_4',
      title: 'Study Session: Consensus Algorithms',
      start: at(0, 18, 30),
      end: at(0, 19, 30),
      category: 'Learning',
      location: 'Study Room',
      linkedTaskId: 't_2',
      source: 'LifeOS',
    ),
    CalendarEventItem(
      id: 'e_5',
      title: 'Evening Walk & Reflection',
      start: at(1, 17, 30),
      end: at(1, 18, 15),
      category: 'Health',
      location: 'Neighborhood',
      source: 'Google Calendar',
    ),
    CalendarEventItem(
      id: 'e_6',
      title: 'Weekly Review & Goal Check-In',
      start: at(2, 19, 0),
      end: at(2, 19, 45),
      category: 'Personal',
      location: 'Home Office',
      recurrence: RecurrenceKind.weekly,
      source: 'LifeOS',
    ),
  ];

  final reminders = <ReminderItem>[
    ReminderItem(
      id: 'r_1',
      title: 'Start Deep Work: Sync Schema',
      fireAt: at(0, 9, 25),
      category: 'Work',
      linkedType: 'task',
      linkedId: 't_1',
    ),
    ReminderItem(
      id: 'r_2',
      title: 'Submit utility & internet bill (overdue)',
      fireAt: at(0, 12, 0),
      category: 'Personal',
      linkedType: 'task',
      linkedId: 't_3',
    ),
    ReminderItem(
      id: 'r_3',
      title: 'Refill water bottle (1.25L checkpoint)',
      fireAt: at(0, 14, 0),
      category: 'Health',
      recurrence: RecurrenceKind.daily,
      linkedType: 'habit',
      linkedId: 'h_water',
    ),
    ReminderItem(
      id: 'r_4',
      title: 'Read 30 pages before bed',
      fireAt: at(0, 21, 15),
      category: 'Learning',
      recurrence: RecurrenceKind.daily,
      linkedType: 'habit',
      linkedId: 'h_read',
    ),
  ];

  // Generate 84 days of immutable activity events for charts & Stage 1 insights.
  final activities = <ActivityEvent>[];
  const categories = ['Work', 'Health', 'Learning', 'Personal'];
  for (var d = 0; d < 84; d++) {
    final day = today.subtract(Duration(days: d));
    final isMidweek = day.weekday >= 2 && day.weekday <= 4;
    final tasksToday = isMidweek ? 4 + rng.nextInt(4) : 2 + rng.nextInt(3);

    for (var i = 0; i < tasksToday; i++) {
      final cat = categories[rng.nextInt(categories.length)];
      // Morning bias for peak productivity detection.
      final hour = rng.nextDouble() < 0.62 ? 8 + rng.nextInt(4) : 13 + rng.nextInt(7);
      activities.add(ActivityEvent(
        id: 'act_t_${d}_$i',
        type: ActivityType.taskCompleted,
        timestamp: day.add(Duration(hours: hour, minutes: rng.nextInt(55))),
        category: cat,
        durationMinutes: 25 + rng.nextInt(45),
      ));
    }

    if (rng.nextDouble() < 0.35) {
      activities.add(ActivityEvent(
        id: 'act_def_$d',
        type: ActivityType.taskDeferred,
        timestamp: day.add(Duration(hours: 16 + rng.nextInt(4))),
        category: 'Personal',
      ));
    }

    final habitHits = 3 + rng.nextInt(4);
    for (var h = 0; h < habitHits; h++) {
      activities.add(ActivityEvent(
        id: 'act_h_${d}_$h',
        type: ActivityType.habitDone,
        timestamp: day.add(Duration(hours: 7 + h * 3)),
        category: h.isEven ? 'Health' : 'Learning',
        durationMinutes: 20 + rng.nextInt(25),
      ));
    }
  }

  return SeedBundle(
    goals: goals,
    tasks: tasks,
    habits: habits,
    notes: notes,
    events: events,
    reminders: reminders,
    activities: activities,
  );
}
