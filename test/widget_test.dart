import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/local_persistence.dart';
import 'package:lifeos/core/state/life_store.dart';
import 'package:lifeos/main.dart';
import 'package:material_ui/material_ui.dart';

class _InMemoryPersistence extends LocalPersistence {
  String? _data;

  @override
  Future<String?> readState() async => _data;

  @override
  Future<void> writeState(String json) async {
    _data = json;
  }
}

void main() {
  testWidgets('LifeOS boots to Daily Pulse dashboard and switches tabs', (tester) async {
    final store = LifeStore(persistence: _InMemoryPersistence());
    await store.init();

    await tester.pumpWidget(LifeOSApp(initialStore: store));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Daily Pulse'), findsOneWidget);
    expect(find.text('Habit Check-Ins'), findsOneWidget);

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Tasks')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Today'), findsWidgets);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Habits')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Consistency Overview'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Calendar')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Habit Target Windows'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Notes')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('PINNED'), findsOneWidget);
  });
}
