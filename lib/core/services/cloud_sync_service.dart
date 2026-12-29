import '../models/models.dart';

class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.providerName,
    required this.connected,
    required this.lastSyncedAt,
    required this.pendingChanges,
    required this.statusMessage,
  });

  final String providerName;
  final bool connected;
  final DateTime? lastSyncedAt;
  final int pendingChanges;
  final String statusMessage;
}

/// Abstract cloud sync contract so Firebase Auth + Cloud Firestore
/// (or any self-hosted backend) plugs directly into LifeStore without
/// rewriting UI or domain logic.
abstract class CloudSyncAdapter {
  Future<SyncStatusSnapshot> pushOutbox(List<SyncOutboxItem> outbox);
  Future<SyncStatusSnapshot> status(int pendingCount);
}

class LocalOutboxSyncAdapter implements CloudSyncAdapter {
  DateTime? _lastSyncAttempt;

  @override
  Future<SyncStatusSnapshot> pushOutbox(List<SyncOutboxItem> outbox) async {
    _lastSyncAttempt = DateTime.now();
    await Future<void>.delayed(const Duration(milliseconds: 380));
    return SyncStatusSnapshot(
      providerName: 'Cloud Sync (Firestore Adapter Ready)',
      connected: false,
      lastSyncedAt: _lastSyncAttempt,
      pendingChanges: outbox.length,
      statusMessage: outbox.isEmpty
          ? 'Local-first store up to date. Connect Google Cloud to enable real-time multi-device sync.'
          : '${outbox.length} change(s) queued safely in local outbox for cloud push.',
    );
  }

  @override
  Future<SyncStatusSnapshot> status(int pendingCount) async {
    return SyncStatusSnapshot(
      providerName: 'Cloud Sync (Firestore Adapter Ready)',
      connected: false,
      lastSyncedAt: _lastSyncAttempt,
      pendingChanges: pendingCount,
      statusMessage: pendingCount == 0
          ? 'All local data persisted on-device.'
          : '$pendingCount local change(s) awaiting cloud connection.',
    );
  }
}

/// Parses simplified Google Keep Takeout JSON exports into LifeOS NoteItems.
List<NoteItem> parseKeepTakeoutNotes(List<Map<String, dynamic>> rawNotes) {
  final now = DateTime.now();
  return rawNotes.asMap().entries.map((entry) {
    final i = entry.key;
    final j = entry.value;
    final listContent = (j['listContent'] as List?) ?? const [];
    final checklist = listContent
        .asMap()
        .entries
        .map((c) => ChecklistItem(
              id: 'keep_c_${i}_${c.key}',
              text: (c.value as Map<String, dynamic>)['text'] as String? ?? '',
              checked: (c.value)['isChecked'] as bool? ?? false,
            ))
        .toList();
    final labels = ((j['labels'] as List?) ?? const [])
        .map((l) => (l as Map<String, dynamic>)['name'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    return NoteItem(
      id: 'keep_${now.microsecondsSinceEpoch}_$i',
      title: (j['title'] as String?)?.isNotEmpty == true ? j['title'] as String : 'Imported Keep Note',
      body: j['textContent'] as String? ?? '',
      checklist: checklist,
      pinned: j['isPinned'] as bool? ?? false,
      colorKey: _mapKeepColor(j['color'] as String?),
      labels: labels.isEmpty ? ['Imported'] : labels,
      updatedAt: now,
      syncState: SyncState.pendingPush,
    );
  }).toList();
}

String _mapKeepColor(String? keepColor) {
  return switch ((keepColor ?? '').toUpperCase()) {
    'GREEN' => 'emerald',
    'BLUE' || 'CERULEAN' => 'cobalt',
    'YELLOW' || 'ORANGE' => 'amber',
    'RED' || 'PINK' => 'coral',
    'TEAL' => 'teal',
    _ => 'default',
  };
}
