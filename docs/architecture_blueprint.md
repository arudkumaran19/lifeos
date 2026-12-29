# LifeOS — Product Vision, Architecture & UX Blueprint

A unified, offline-first personal operating system that consolidates **Google Tasks**, **Google Calendar**, and **Google Keep** into one connected ecosystem—powered by flexible habit tracking, actionable reminders, rich visual analytics, and an evolving personalized insights layer.

---

## 1. Core Architectural Principle: One Unified Item Graph

Generic productivity apps fail because tasks, notes, calendar events, and habits live in isolated silos. Here, every entity participates in a single **linked graph** backed by a shared activity log (`activity_events`), so the app can answer cross-cutting questions like *"How do my deep-work calendar blocks affect my task completion and habit streaks?"*

```mermaid
erDiagram
    GOAL ||--o{ TASK : advances
    GOAL ||--o{ HABIT : builds
    PROJECT ||--o{ TASK : groups
    PROJECT ||--o{ NOTE : documents
    PROJECT ||--o{ CALENDAR_EVENT : schedules
    TASK ||--o{ SUBTASK : contains
    TASK ||--o{ REMINDER : triggers
    HABIT ||--o{ HABIT_LOG : records
    HABIT ||--o{ REMINDER : triggers
    NOTE ||--o{ NOTE_LINK : connects
    TASK ||--o{ NOTE_LINK : links
    HABIT ||--o{ NOTE_LINK : links
    CALENDAR_EVENT ||--o{ NOTE_LINK : links
    CALENDAR_EVENT ||--o{ REMINDER : triggers
    CALENDAR_EVENT ||--o{ TIME_BLOCK : maps_to
    TASK ||--o{ TIME_BLOCK : scheduled_as
    EXTERNAL_SYNC_LINK ||--|| TASK : syncs
    EXTERNAL_SYNC_LINK ||--|| CALENDAR_EVENT : syncs
    ACTIVITY_EVENT }o--|| GOAL : attributes
```

### Why This Design Works
- **Zero Duplication**: Promoting a Keep-style note/checklist item into a Task or dragging a Task onto the Calendar creates a `time_block` or `note_link` reference rather than copying data.
- **Immutable Event Stream (`activity_events`)**: Every completion, deferral, habit check-in, snooze, or note conversion appends a timestamped event with category and duration. All dashboards, streaks, heatmaps, and future ML/heuristic insights read from this single stream.
- **Sync-Ready Identity**: Every mutable record carries `id` (UUIDv7), `updated_at`, `deleted_at` (tombstone), `sync_state`, and optional `external_sync_link` (`provider`, `external_id`, `etag`, `last_synced_at`) so offline-first edits and bidirectional sync remain conflict-safe.

---

## 2. Essential Modules

| Module | Key Capabilities | Key Extensions Beyond Basic CRUD |
| :--- | :--- | :--- |
| **A. Personal Tasks** | Lists, categories, tags, priorities (P1–P4), subtasks, descriptions, deadlines, recurrence rules (RRULE), statuses (`Not Started`, `In Progress`, `Completed`, `Deferred`) | Deferral counter & reason tracking (feeds "frequently postponed" insight); one-tap time-blocking onto Calendar; List & Calendar views |
| **B. Habit Tracking** | Positive ("build") and negative ("reduce/quit") habits; flexible schedules (daily, X times/week, specific weekdays, interval); streak & consistency metrics | Grace/freeze-day support, habit stacking links (e.g., *after morning coffee*), weekly/monthly rollups, correlation with mood/energy/time |
| **C. Notes & Knowledge (Keep-inspired)** | Instant quick capture, text notes, interactive checklists, pinned notes, color accents, custom labels, full-text search, long-form structured notes (Markdown) | One-tap conversion (*Note/Checklist → Task or Reminder*); bidirectional links to tasks, habits, events, and projects |
| **D. Calendar & Schedule** | Day, Week, and Month views; recurring events (RRULE); event categories (work, study, personal, health); color-coded timelines | Unified agenda merging scheduled events, task deadlines, time-blocked tasks, and habit target windows in a single timeline |
| **E. Smart Reminders** | Time-based, date-based, recurring, habit nudges, deadline warnings, event alerts, overdue digests, quiet hours & notification preferences | Actionable notification triggers: **Complete**, **Snooze (15m / 1h / Tomorrow)**, or **Open Activity**—recorded back into `activity_events` |
| **F. Dashboard & Analytics** | Daily overview, completed vs pending, habit %, timeline, streaks, weekly/monthly comparisons, goal progress, time allocation | Radar, Line, Bar, Heatmap, Donut, Calendar activity view, and Progress Rings—all drill-down interactive |
| **G. Personalized Insights** | Rule-based pattern detection v1 → statistical/AI recommendation layer v2 | Peak productivity days/hours, postponement alerts, category balance drift, habit drop-off predictors, weekly review summary |

---

## 3. System Architecture (Offline-First & Extensible)

```mermaid
flowchart TD
    UI["Mobile UI Layer<br/>(5-Tab Shell + Quick Capture Sheet)"]
    VM["State & ViewModels<br/>(Reactive Queries / Optimistic Updates)"]
    DOM["Domain Layer<br/>(Use Cases: TaskEngine, HabitEngine, ReminderScheduler, AnalyticsAggregator)"]
    INS["Insights Layer<br/>(Pattern Detectors & Recommendation Rules)"]
    REPO["Repository Layer<br/>(Unified CRUD + Conflict Resolution)"]
    DB[("Local Database<br/>(SQLite / IndexedDB — Source of Truth)")]
    NOTIF["OS Notification Scheduler<br/>(Local Actionable Triggers)"]
    SYNC["Sync Adapter Engine<br/>(Outbox Queue + Delta Pull + ETag Check)"]
    GAPI["Google APIs<br/>(Calendar API v3, Tasks API v1, Keep Import/Adapter)"]
    CLOUD["Optional Cloud Sync<br/>(Backup / Multi-device Sync)"]

    UI --> VM --> DOM
    DOM --> INS
    DOM --> REPO
    DOM --> NOTIF
    REPO --> DB
    REPO --> SYNC
    SYNC <--> GAPI
    SYNC <--> CLOUD
```

### Key Engineering Decisions
1. **Local-First Read/Write**: Every tap commits immediately to local storage (`SQLite` on mobile or `IndexedDB`/local store for web/PWA), keeping interactions under 16ms even offline.
2. **Outbox Sync Queue**: Network operations never block the UI. Changes enqueue into a durable `sync_outbox` table and flush with exponential backoff when online.
3. **Recurrence Engine (RFC 5545 `RRULE`)**: One shared recurrence library powers recurring tasks, habits, calendar events, and reminders identically—avoiding mismatched edge cases across timezones and DST.
4. **Timezone Safety**: Store absolute timestamps in UTC (`created_at`, `completed_at`, `event_start_utc`) plus original IANA timezone (`Asia/Colombo`, etc.) for local-time habits and recurring events.

---

## 4. Google Integrations & Bidirectional Sync Strategy

> [!IMPORTANT]
> **API Access Reality Check**: Not all three Google products expose equal public APIs for personal accounts. Designing around this upfront prevents architectural dead ends.

| Service | Public Consumer API | Sync Capability | Recommended Strategy |
| :--- | :--- | :--- | :--- |
| **Google Calendar** | **Calendar API v3** (OAuth 2.0) | Full bidirectional sync | Incremental sync using `syncToken` + `etag` conflict detection (last-write-wins or prompt on overlap). Map calendars to LifeOS categories. |
| **Google Tasks** | **Tasks API v1** (OAuth 2.0) | Full bidirectional sync | Map Task Lists ↔ LifeOS lists. Note: Google Tasks lacks priorities, tags, and true subtasks beyond 1 level—store rich metadata locally and merge cleanly via `external_sync_link`. |
| **Google Keep** | **Restricted** (Workspace Enterprise Admin API only) | No public consumer OAuth API | Provide **one-click Google Keep Takeout (`.json`/`.html`) importer**, mobile **Share Sheet quick capture**, and optional **Google Drive-backed JSON backup/sync** for notes across devices. |

---

## 5. Illustrative Dashboard & Data Visualizations

To keep the dashboard rich yet uncluttered, organize it into **3 scannable vertical tiers**:

1. **Today's Pulse (Above the Fold)**
   - **Greeting + Daily Focus Score ring** (composite of tasks done, habits hit, and planned time respected).
   - **Dual compact rings**: Tasks (`completed / total`) & Habits (`% today`).
   - **Next Up strip**: Live upcoming calendar event / reminder with quick action.
2. **Actionable Today**
   - **Chronological Activity Timeline**: Merged events + time-blocked tasks + habit windows, with quick check-off.
   - **Active Habit Streaks row**: Horizontal pill strip showing streak flame/count and 1-tap toggle.
3. **Deep Analytics (Tab or Expandable Section)**
   - **Radar Chart**: Balance across 5–6 life dimensions (e.g., *Deep Work, Health, Learning, Personal, Admin, Consistency*).
   - **Line Chart**: 7d / 30d / 90d productivity score & habit consistency trend with previous-period dashed comparison.
   - **Bar Chart**: Daily & weekly task completions vs deferred/overdue.
   - **Contribution Heatmap**: 12-week habit & activity density grid (tap any day to inspect).
   - **Donut Chart**: Time allocation & task distribution by category.
   - **Goal Progress Bars**: Multi-milestone progress tracking linked to real tasks and habits.

### Personalized Insights Engine (2-Stage Evolution)
- **Stage 1 (Deterministic Analytics — Built-in Offline)**
  - *Peak Window*: Groups `activity_events` by day-of-week × hour-of-day to detect peak completion windows.
  - *Postponement Radar*: Flags tasks with `defer_count >= 3` and suggests breaking down, rescheduling, or archiving.
  - *Habit Drop-Off Alert*: Detects when a habit's 14-day rate drops >20% below its 60-day baseline.
  - *Category Drift*: Highlights imbalance when a core goal category receives <10% of planned time for 2 consecutive weeks.
- **Stage 2 (Adaptive Recommendation Layer — Future)**
  - Weekly digest generator proposing schedule adjustments (e.g., moving hard study sessions into peak morning blocks) using accumulated historical patterns.

---

## 6. Mobile-First UI/UX & Information Architecture

### Navigation Shell (Thumb-Friendly, Minimal Interaction)
A persistent **5-destination bottom navigation bar** paired with a **global Quick Capture (+) action sheet** accessible from every screen:

1. **Today (Home Dashboard)** — Daily Pulse, unified timeline, active streaks, top insights, overdue nudge.
2. **Tasks** — Smart views (*Today, Upcoming, Overdue, All*), List/Calendar toggle, filter chips by category/priority/status.
3. **Habits** — Today's check-ins (build & reduce), streak cards, consistency heatmap, weekly/monthly summary.
4. **Calendar** — Day / Week / Month views, unified event + task + reminder layer, drag-to-schedule.
5. **Notes** — Masonry/grid Keep-style view, pinned section, instant search & labels, color accents, 1-tap *Convert to Task*.

> **Analytics & Insights** opens directly from the Dashboard's *Deep Insights* button or a top header icon, keeping the bottom bar clean at 5 items.

### Quick Capture (+) Universal Flow
One tap opens a smart bottom sheet that lets you create in <2 seconds:
- **Note / Checklist** (instant Save, optional pin/color/label)
- **Task** (title + smart date chip + priority + list)
- **Habit Log / New Habit**
- **Event / Time Block**
- **Reminder**

### Visual Design System (Light & Dark Themes)
- **Aesthetic**: Calm, modern, high-craft precision (think tactile cards, generous whitespace, crisp tabular numerals for metrics, zero visual clutter).
- **Color Palette (No purple-on-dark clichés)**:
  - **Light**: Warm porcelain background (`#F7F7F5`), crisp white surface (`#FFFFFF`), slate ink (`#14181F`), subtle hairlines (`#E6E8EC`).
  - **Dark**: Deep graphite canvas (`#0E1116`), elevated charcoal surface (`#161B22`), soft off-white ink (`#F0F3F6`), muted borders (`#262C36`).
  - **Semantic Accents**: Emerald (`#10B981` — habits/completion), Cobalt (`#3B82F6` — calendar/focus), Amber (`#F59E0B` — reminders/deferred), Coral (`#EF4444` — overdue/reduce habits), Teal (`#14B8A6` — learning/notes).
- **Typography**: Clean geometric sans (`Inter` or `Plus Jakarta Sans`) with `font-variant-numeric: tabular-nums` on every metric, countdown, and streak.
- **Note Colors**: Desaturated, high-contrast pastel tints in light mode and subtle tinted slate surfaces in dark mode so notes stay readable in both themes.

---

## 7. Phased Implementation Roadmap

1. **Phase 1 — Foundation & Unified Design System**
   - App shell, navigation, light/dark theme tokens, unified data store, `activity_events` log, Quick Capture (+) sheet, and rich realistic seed data for immediate exploration.
2. **Phase 2 — Core Modules (Connected)**
   - Tasks (subtasks, priorities, statuses, recurrence, defer tracking), Habits (build & reduce, streaks, freeze days), Keep-style Notes (checklists, pins, colors, labels, *Convert to Task*), and Calendar (Day/Week/Month unified timeline).
3. **Phase 3 — Illustrative Dashboard & Analytics**
   - Interactive Radar, Line, Bar, Heatmap, Donut, and Progress Ring visualizations driven live by the unified data store + Stage 1 deterministic Insights engine.
4. **Phase 4 — Reminders, Sync & Persistence**
   - Actionable reminder system (Complete / Snooze / Open), Google Calendar & Tasks OAuth bidirectional sync adapters, Keep Takeout importer, and optional cloud backup/multi-device sync.
5. **Phase 5 — Intelligent Personalization Layer**
   - Adaptive scheduling suggestions, automated weekly reviews, and deeper cross-module behavioral correlations.
