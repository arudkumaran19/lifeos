import 'package:material_ui/material_ui.dart';

import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsSyncScreen extends StatelessWidget {
  const SettingsSyncScreen({super.key, required this.store});
  final LifeStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.life;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Sync')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final s = store.settings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Appearance
                    const SectionHeader(title: 'Appearance', subtitle: 'Deep graphite dark is default'),
                    const SizedBox(height: 10),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Dark Mode', style: TextStyle(color: c.ink, fontWeight: FontWeight.w600)),
                        subtitle: Text('Deep graphite high-contrast theme', style: TextStyle(color: c.inkFaint, fontSize: 12)),
                        value: s.darkMode,
                        onChanged: (_) => store.toggleDarkMode(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Cloud Sync & Outbox
                    const SectionHeader(
                      title: 'Cloud Sync Engine',
                      subtitle: 'Offline-first store with Firestore adapter ready',
                    ),
                    const SizedBox(height: 10),
                    SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cloud_sync_outlined, color: c.cobalt, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  store.lastSyncStatus?.providerName ?? 'Cloud Sync (Adapter Ready)',
                                  style: TextStyle(color: c.ink, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusPill(
                                label: '${store.outbox.length} queued',
                                color: store.outbox.isEmpty ? c.emerald : c.amber,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            store.lastSyncStatus?.statusMessage ??
                                'All changes are persisted locally on-device and queued in the durable sync outbox.',
                            style: TextStyle(color: c.inkMuted, fontSize: 12.5),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: store.isSyncing
                                  ? null
                                  : () async {
                                      final snap = await store.triggerSync();
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(snap.statusMessage)),
                                        );
                                      }
                                    },
                              icon: store.isSyncing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.sync_rounded, size: 18),
                              label: Text(store.isSyncing ? 'Checking outbox...' : 'Run Sync Check'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Google Integrations
                    const SectionHeader(
                      title: 'Google Ecosystem Integrations',
                      subtitle: 'Calendar API v3, Tasks API v1 & Keep Takeout',
                    ),
                    const SizedBox(height: 10),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Google Calendar Bidirectional Sync',
                                style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                            subtitle: Text('Uses syncToken + ETag delta sync',
                                style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
                            value: s.googleCalendarConnected,
                            onChanged: (v) =>
                                store.updateSettings(s.copyWith(googleCalendarConnected: v)),
                          ),
                          Divider(color: c.border),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Google Tasks Bidirectional Sync',
                                style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                            subtitle: Text('Maps Task Lists & retains rich local metadata',
                                style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
                            value: s.googleTasksConnected,
                            onChanged: (v) =>
                                store.updateSettings(s.copyWith(googleTasksConnected: v)),
                          ),
                          Divider(color: c.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Import Google Keep Takeout Notes',
                                style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                            subtitle: Text('Consumer Keep API is restricted; import JSON exports directly',
                                style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
                            trailing: TextButton(
                              onPressed: () {
                                final count = store.importKeepTakeoutSample();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Imported $count note(s) into Notes')),
                                );
                              },
                              child: const Text('Import'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Reminders
                    const SectionHeader(title: 'Smart Reminders', subtitle: 'Quiet hours & actionable alerts'),
                    const SizedBox(height: 10),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Actionable Reminders',
                                style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                            subtitle: Text('Complete, snooze, or open directly from alerts',
                                style: TextStyle(color: c.inkFaint, fontSize: 11.5)),
                            value: s.smartRemindersEnabled,
                            onChanged: (v) =>
                                store.updateSettings(s.copyWith(smartRemindersEnabled: v)),
                          ),
                          Divider(color: c.border),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Quiet Hours', style: TextStyle(color: c.ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                            trailing: StatusPill(
                              label: '${s.quietHoursStart} – ${s.quietHoursEnd}',
                              color: c.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Data controls
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.restore_rounded, color: c.coral),
                        title: Text('Reset Demo Data', style: TextStyle(color: c.coral, fontWeight: FontWeight.w600)),
                        subtitle: Text('Restores realistic 12-week dataset', style: TextStyle(color: c.inkFaint, fontSize: 12)),
                        onTap: () async {
                          await store.resetDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Demo dataset restored')),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
