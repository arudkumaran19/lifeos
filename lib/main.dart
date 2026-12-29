import 'package:material_ui/material_ui.dart';

import 'core/state/life_store.dart';
import 'core/theme/app_theme.dart';
import 'screens/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LifeOSApp());
}

class LifeOSApp extends StatefulWidget {
  const LifeOSApp({super.key, this.initialStore});
  final LifeStore? initialStore;

  @override
  State<LifeOSApp> createState() => _LifeOSAppState();
}

class _LifeOSAppState extends State<LifeOSApp> {
  late final LifeStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.initialStore ?? LifeStore();
    if (!_store.initialized) {
      _store.init();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'LifeOS',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          themeMode: _store.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: _store.initialized
              ? AppShell(store: _store)
              : Scaffold(
                  backgroundColor: LifeColors.dark.bg,
                  body: Center(
                    child: CircularProgressIndicator(color: LifeColors.dark.emerald),
                  ),
                ),
        );
      },
    );
  }
}
