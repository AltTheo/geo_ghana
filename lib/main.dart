import 'package:material_ui/material_ui.dart';

import 'screens/map_screen.dart';
import 'screens/report_screen.dart';
import 'screens/routes_screen.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets/app_drawer.dart';

/// Optional launch flags for testing sessions, e.g.
/// `flutter run --dart-define=GG_TAB=1 --dart-define=GG_NO_INTRO=true`
const _startTab = int.fromEnvironment('GG_TAB');
const _noIntro = bool.fromEnvironment('GG_NO_INTRO');

void main() {
  runApp(GeoGhanaApp(state: AppState()..tab = _startTab.clamp(0, 2), showIntro: !_noIntro));
}

class GeoGhanaApp extends StatelessWidget {
  final AppState state;
  final bool showIntro;
  const GeoGhanaApp({super.key, required this.state, this.showIntro = true});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Geo Ghana',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: state.themeMode,
        home: Shell(s: state, showIntro: showIntro),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final AppState s;
  final bool showIntro;
  const Shell({super.key, required this.s, this.showIntro = true});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  AppState get s => widget.s;

  @override
  void initState() {
    super.initState();
    if (widget.showIntro) WidgetsBinding.instance.addPostFrameCallback((_) => _intro());
  }

  void _intro() {
    showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Geo Ghana prototype'),
        content: const Text(
          'Demo data, not live. Every report, flood and confirmation here is made up '
          'to show how the app would work.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Got it'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      backgroundColor: p.panel,
      extendBody: true, // content runs behind the floating nav bar
      drawer: AppDrawer(s: s),
      drawerScrimColor: Colors.black26, // lighter scrim so the frosted menu reads
      body: IndexedStack(
        index: s.tab,
        children: [
          MapScreen(s: s),
          ReportScreen(s: s),
          RoutesScreen(s: s),
        ],
      ),
      bottomNavigationBar: _dock(p),
    );
  }

  Widget _dock(Palette p) {
    const tabs = [
      (Icons.map_outlined, 'Map'),
      (Icons.warning_amber_rounded, 'Report'),
      (Icons.alt_route, 'Routes'),
    ];
    // No background: the pill floats over the content behind it.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: p.panel,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: p.line),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 14, offset: Offset(0, 4))],
          ),
          child: Row(children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: s.tab == i,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => s.setTab(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: s.tab == i ? GG.red.withValues(alpha: .12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(tabs[i].$1, size: 22, color: s.tab == i ? GG.red : p.muted),
                        const SizedBox(height: 3),
                        Text(
                          tabs[i].$2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: s.tab == i ? GG.red : p.muted,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
