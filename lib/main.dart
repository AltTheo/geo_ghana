import 'package:material_ui/material_ui.dart';

import 'screens/alerts_screen.dart';
import 'screens/map_screen.dart';
import 'screens/report_screen.dart';
import 'screens/routes_screen.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets/adaptive.dart';
import 'widgets/app_drawer.dart';

/// Optional launch flags for testing sessions, e.g.
/// `flutter run --dart-define=GG_NO_INTRO=true --dart-define=GG_PAGE=report`
/// GG_PAGE opens a page over the map at launch: `report`, `routes` or
/// `alerts`, or `whereto` to start with the "Where to?" sheet open.
const _startPage = String.fromEnvironment('GG_PAGE');
const _noIntro = bool.fromEnvironment('GG_NO_INTRO');

void main() {
  runApp(GeoGhanaApp(state: AppState(), showIntro: !_noIntro, startPage: _startPage));
}

class GeoGhanaApp extends StatelessWidget {
  final AppState state;
  final bool showIntro;
  final String startPage;
  const GeoGhanaApp({super.key, required this.state, this.showIntro = true, this.startPage = ''});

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
        home: Shell(s: state, showIntro: showIntro, startPage: startPage),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final AppState s;
  final bool showIntro;
  final String startPage;
  const Shell({super.key, required this.s, this.showIntro = true, this.startPage = ''});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  AppState get s => widget.s;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final page = switch (widget.startPage) {
        'report' => ReportScreen(s: s),
        'routes' => RoutesScreen(s: s),
        'alerts' => AlertsScreen(s: s),
        _ => null,
      };
      if (page != null) Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
      if (widget.showIntro) _intro();
    });
  }

  void _intro() {
    showAppDialog(
      context,
      title: 'Geo Ghana prototype',
      message: 'Demo data, not live. Every report, flood and confirmation here is made up '
          'to show how the app would work.',
      actions: const [SheetAction('Got it', primary: true)],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Map only: Report and Routes open from buttons on the map.
    return Scaffold(
      backgroundColor: Palette.of(context).panel,
      drawer: AppDrawer(s: s),
      drawerScrimColor: Colors.black26, // lighter scrim so the frosted menu reads
      body: MapScreen(s: s, openSheet: widget.startPage == 'whereto'),
    );
  }
}
