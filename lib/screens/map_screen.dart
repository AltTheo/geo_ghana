import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/adaptive.dart';
import '../widgets/common.dart';
import '../widgets/map_painter.dart';
import 'alerts_screen.dart';
import 'report_screen.dart';
import 'routes_screen.dart';

class MapScreen extends StatefulWidget {
  final AppState s;
  /// Start with the "Where to?" sheet open (launch flag GG_PAGE=whereto).
  final bool openSheet;
  const MapScreen({super.key, required this.s, this.openSheet = false});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  AppState get s => widget.s;

  final _tc = TransformationController();
  Matrix4? _home;
  double _lastWidth = 0;

  late final AnimationController _drivers =
      AnimationController(vsync: this, duration: const Duration(seconds: 40));

  final _speed = ValueNotifier<double>(0);
  Timer? _speedTimer;
  final _rnd = Random();

  bool _sheetOpen = false;
  final _search = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _search.text = s.dest;
    _sheetOpen = widget.openSheet;
    s.addListener(_syncAnimation);
    _syncAnimation();
    _speedTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final target = s.driving ? 36 + sin(DateTime.now().millisecondsSinceEpoch / 4000) * 12 + _rnd.nextDouble() * 3 : 0;
      _speed.value += (target - _speed.value) * .3;
    });
  }

  void _syncAnimation() {
    if (s.dataSaver) {
      _drivers.stop();
    } else if (!_drivers.isAnimating) {
      _drivers.repeat();
    }
  }

  @override
  void dispose() {
    s.removeListener(_syncAnimation);
    _drivers.dispose();
    _speedTimer?.cancel();
    _speed.dispose();
    _search.dispose();
    _focus.dispose();
    _tc.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ actions

  void _open(Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  void _recentre() {
    if (_home != null) _tc.value = _home!.clone();
  }

  void _setSheet(bool open) {
    setState(() => _sheetOpen = open);
    if (!open) _focus.unfocus();
  }

  void _pick(String name) {
    s.setDest(name);
    _search.text = name;
    _setSheet(false);
    _recentre();
    toast(context, 'Route to $name is on the map.');
  }

  void _startNav() {
    s.startNav();
    _setSheet(false);
    toast(context, s.muted ? 'Navigation started. Voice directions are muted.' : 'Navigation started. Voice directions on.');
  }

  void _go() {
    final ahead = s.mapRoutes;
    if (ahead.isEmpty) return _startNav();
    showActionSheet(
      context,
      title: 'Community route ahead',
      message: 'Other drivers say they have used ${ahead.first.name}. It is not an official route. '
          'We can’t guarantee it is safe or that the road is in good condition.',
      actions: [
        SheetAction('Use shortcut', primary: true, onPressed: _startNav),
        SheetAction('Stay on the main road', onPressed: _startNav),
      ],
    );
  }

  void _share() {
    final text = 'I am heading to ${s.dest} with Geo Ghana. ETA ${s.eta}. (Demo trip, not a live link.)';
    Clipboard.setData(ClipboardData(text: text));
    toast(context, 'Trip details copied. Paste them in a message.');
  }

  void _hazardSheet(Hazard h) {
    showActionSheet(
      context,
      tag: h.pending ? Tag.pending('Waiting for confirmations', context) : Tag.ok('Confirmed by ${h.confirms} drivers'),
      title: h.type.name,
      message: 'Reported ${h.age}. Demo data, not a live report.'
          '${h.type.key == 'caution' ? ' Areas are only flagged after several drivers confirm, so one person can’t label a neighbourhood.' : ''}',
      actions: [
        SheetAction('Still there', primary: true, onPressed: () {
          s.confirmHazard(h);
          toast(context, 'Thanks. Confirmation added.', icon: Icons.check_circle_outline);
        }),
        SheetAction('It has cleared', onPressed: () {
          s.clearHazard(h);
          toast(context, 'Thanks. Marked as cleared.', icon: Icons.check_circle_outline);
        }),
      ],
    );
  }

  void _poiSheet(Poi p) {
    final metres = ((p.pos - me).distance * 5 / 10).round() * 10;
    showActionSheet(
      context,
      tag: Tag.pending('Demo data', context),
      title: p.type.name,
      message: 'About $metres m from you. Example location, not a real business.',
      actions: [
        SheetAction('Add as a stop', primary: true, onPressed: () => toast(context, '${p.type.name} added as a stop.')),
      ],
      cancelLabel: 'Close',
    );
  }

  void _routeSheet(CommunityRoute r) {
    showActionSheet(
      context,
      tag: Tag.pending(r.inReview ? 'With Geo Ghana team for review' : 'Community route, not official', context),
      title: r.name,
      message: '${r.detail} Used by ${r.drivers} drivers.',
      extra: const CommunityWarning(),
      actions: [
        SheetAction('Use this route', primary: true, onPressed: () {
          toast(context, 'Routing via ${r.name}. Take care, this road is unverified.');
        }),
      ],
      cancelLabel: 'Close',
    );
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Stack(children: [
      Positioned.fill(child: _map(p)),
      // Left column of map buttons
      Positioned(
        left: 12,
        top: top + 12,
        child: Column(children: [
          _Fab(icon: Icons.menu, label: 'Menu', onTap: () => Scaffold.of(context).openDrawer()),
          _Fab(
            icon: Icons.notifications_none,
            label: 'Alerts',
            badge: s.alerts.length,
            onTap: () => _open(AlertsScreen(s: s)),
          ),
          _Fab(
            icon: s.muted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
            label: s.muted ? 'Unmute voice directions' : 'Mute voice directions',
            onTap: () {
              s.toggleMute();
              toast(context, s.muted ? 'Voice directions muted.' : 'Voice directions on.');
            },
          ),
          _Fab(
            icon: s.recording ? Icons.stop_rounded : Icons.radio_button_checked,
            iconColor: s.recording ? Colors.white : GG.red,
            bg: s.recording ? GG.red : null,
            label: s.recording ? 'Stop recording' : 'Record this drive',
            onTap: () => toast(context, s.toggleRecording()),
          ),
        ]),
      ),
      // Right column: Report and Routes open their pages. When the flood
      // banner is hidden, its warning button sits underneath.
      Positioned(
        right: 12,
        top: top + 12,
        child: Column(children: [
          _Fab(
            icon: Icons.warning_amber_rounded,
            iconColor: GG.red,
            caption: 'Report',
            label: 'Report a problem',
            onTap: () => _open(ReportScreen(s: s)),
          ),
          _Fab(
            icon: Icons.alt_route,
            iconColor: GG.green,
            caption: 'Routes',
            label: 'Route discovery',
            onTap: () => _open(RoutesScreen(s: s)),
          ),
          if (!s.bannerVisible)
            _Fab(
              icon: Icons.water,
              iconColor: GG.blue,
              label: 'Show flood alert',
              onTap: () => s.setBanner(true),
            ),
        ]),
      ),
      // Flood banner, between the left and right button columns
      if (s.bannerVisible) Positioned(left: 68, right: 84, top: top + 12, child: _banner()),
      Align(alignment: Alignment.bottomCenter, child: _bottom(p)),
    ]);
  }

  Widget _banner() {
    final fast = s.mode == RouteMode.fast;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 40, 10),
      decoration: BoxDecoration(color: fast ? GG.blue : GG.green, borderRadius: BorderRadius.circular(14)),
      child: Stack(clipBehavior: Clip.none, children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(
              text: fast ? 'Sample flood alert: Odaw crossing. ' : 'Route avoids the flood. ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(
              text: fast
                  ? 'Example of a 4-driver confirmation. Fastest route goes through it.'
                  : '3 min longer, but roads are smoother and dry.',
            ),
          ]),
          style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35),
        ),
        Positioned(
          right: -32,
          top: -4,
          child: Semantics(
            button: true,
            label: 'Hide alert',
            child: InkWell(
              onTap: () => s.setBanner(false),
              customBorder: const CircleBorder(),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .25), shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _map(Palette p) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth != _lastWidth) {
        _lastWidth = c.maxWidth;
        final scale = c.maxWidth / 360;
        _home = Matrix4.diagonal3Values(scale, scale, 1)
          ..setTranslationRaw(-kWorldOrigin * scale, -kWorldOrigin * scale + 20, 0);
        _tc.value = _home!.clone();
      }
      final fast = s.mode == RouteMode.fast;
      return ColoredBox(
        color: p.map,
        child: InteractiveViewer(
          transformationController: _tc,
          constrained: false,
          minScale: .7,
          maxScale: 3,
          boundaryMargin: const EdgeInsets.all(120),
          child: SizedBox.fromSize(
            size: kWorldSize,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: MapPainter(
                      p: p,
                      route: fast ? s.plan.fast : s.plan.smooth,
                      routeColor: fast ? GG.red : GG.green,
                      end: s.destPlace.pos,
                      communityRoutes: s.mapRoutes,
                    ),
                  ),
                ),
              ),
              for (final t in trafficLights) _trafficLight(t),
              for (final poi in pois)
                if (s.poiOn[poi.type.key] ?? true)
                  _at(poi.pos, 22, _tap('${poi.type.name}, demo', () => _poiSheet(poi), PoiPin(poi.type))),
              for (final r in s.mapRoutes)
                _at(
                  midpoint(r.path),
                  22,
                  _tap(
                    'Community route: ${r.name}',
                    () => _routeSheet(r),
                    Container(
                      decoration: BoxDecoration(
                        color: GG.gold,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.alt_route, size: 12, color: GG.darkInk),
                    ),
                  ),
                ),
              for (final h in s.hazards)
                _at(h.pos, 28, _tap(h.type.name, () => _hazardSheet(h), Opacity(opacity: h.confirms == 0 ? .75 : 1, child: HazardPin(h.type)))),
              _at(
                const Offset(60, 396),
                28,
                _tap(
                  'Flood at Odaw crossing',
                  () => toast(context, 'Demo data: example of a flood confirmed by 4 drivers.'),
                  HazardPin(hazardType('flood')),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _drivers,
                  builder: (context, _) => Stack(clipBehavior: Clip.none, children: [
                    for (final d in movingDrivers)
                      _at(
                        d.at(_drivers.value),
                        26,
                        _tap('Geo Ghana user', () => toast(context, 'Geo Ghana user'), DriverAvatar(color: d.color, letter: d.letter)),
                      ),
                  ]),
                ),
              ),
              _at(me, 44, IgnorePointer(child: Container(decoration: BoxDecoration(color: GG.blue.withValues(alpha: .25), shape: BoxShape.circle)))),
              _at(
                me,
                s.showMe ? 30 : 16,
                _tap(
                  'You',
                  () => toast(context, 'You'),
                  s.showMe
                      ? DriverAvatar(color: s.avatarColor, size: 30)
                      : Container(
                          decoration: BoxDecoration(
                            color: GG.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                ),
              ),
            ]),
          ),
        ),
      );
    });
  }

  Widget _at(Offset pos, double size, Widget child) {
    final c = w(pos);
    return Positioned(left: c.dx - size / 2, top: c.dy - size / 2, width: size, height: size, child: child);
  }

  Widget _tap(String label, VoidCallback onTap, Widget child) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child),
      );

  Widget _trafficLight(Offset at) {
    final c = w(at).translate(13, -17);
    return Positioned(
      left: c.dx - 6,
      top: c.dy - 10,
      width: 12,
      height: 20,
      child: _tap(
        'Traffic light',
        () => toast(context, 'Traffic light. No problems reported (demo data).'),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2B2F36),
            borderRadius: BorderRadius.circular(3.5),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: const Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _Bulb(Color(0xFF5A3434)),
            _Bulb(Color(0xFF5A4F2A)),
            _Bulb(Color(0xFF2ECC71)),
          ]),
        ),
      ),
    );
  }

  Widget _bottom(Palette p) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      // Speedometer, current street, recentre
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          ValueListenableBuilder<double>(
            valueListenable: _speed,
            builder: (context, v, _) {
              final kmh = v.round();
              return Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: p.panel,
                  shape: BoxShape.circle,
                  border: Border.all(color: kmh > 50 ? GG.red : p.line, width: 3),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('${s.mph ? (kmh * .621).round() : kmh}',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, height: 1)),
                  Text(s.mph ? 'mph' : 'km/h', style: TextStyle(fontSize: 10, color: p.muted)),
                ]),
              );
            },
          ),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: p.panel,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.place_outlined, size: 14, color: GG.red),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text('Kaneshie Market Rd',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
          ),
          _Fab(icon: Icons.my_location, label: 'Recentre map', onTap: _recentre, margin: EdgeInsets.zero),
        ]),
      ),
      // The "Where to?" sheet
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: p.panel,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4))],
        ),
        // The sheet runs down behind the floating nav bar; keep its content above it.
        padding: EdgeInsets.fromLTRB(14, 0, 14, 12 + MediaQuery.paddingOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _setSheet(!_sheetOpen),
            onVerticalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -50) _setSheet(true);
              if (v > 50) _setSheet(false);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ),
          _searchField(p),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _sheetOpen
                ? ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
                    child: SingleChildScrollView(child: _sheetContent(p)),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ]),
      ),
    ]);
  }

  Widget _searchField(Palette p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _search,
            focusNode: _focus,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Where to? Try Accra Mall',
              isDense: true,
            ),
            onTap: () {
              _setSheet(true);
              _search.selection = TextSelection(baseOffset: 0, extentOffset: _search.text.length);
            },
            onChanged: (_) => setState(() => _sheetOpen = true),
            onSubmitted: (v) {
              final match = _matches(v);
              if (match.isNotEmpty) {
                _pick(match.first.name);
              } else {
                toast(context, 'Not in the demo. Try Accra Mall or Labadi Beach.');
              }
            },
          ),
        ),
        Semantics(
          button: true,
          label: 'Search by voice',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => toast(context, 'Voice search isn’t in this Flutter demo yet. Type a place instead.'),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: p.panel, shape: BoxShape.circle, border: Border.all(color: p.line)),
              child: const Icon(Icons.mic_none, size: 20),
            ),
          ),
        ),
      ]),
    );
  }

  List<Place> _matches(String v) {
    final q = v.trim().toLowerCase();
    if (q.isEmpty) return [];
    return places.where((pl) => pl.name.toLowerCase().contains(q)).toList();
  }

  Widget _sheetContent(Palette p) {
    final typing = _search.text.trim().isNotEmpty && _search.text != s.dest;
    final matches = typing ? _matches(_search.text) : <Place>[];
    final muted = TextStyle(fontSize: 12, color: p.muted);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (typing && matches.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('No match in the demo. Try Accra Mall, Labadi Beach or Kotoka Airport.',
                style: TextStyle(fontSize: 13, color: p.muted)),
          ),
        for (final m in matches)
          InkWell(
            onTap: () => _pick(m.name),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                const Icon(Icons.place_outlined, size: 18, color: GG.red),
                const SizedBox(width: 10),
                Text(m.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        if (matches.isNotEmpty) const SizedBox(height: 10),
        Text('Quick picks', style: muted),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final pl in places) _Chip(pl.name, on: pl.name == s.dest, onTap: () => _pick(pl.name)),
        ]),
        const SizedBox(height: 10),
        Text('Nearby services', style: muted),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in poiTypes) _Chip(t.short, on: s.poiOn[t.key] ?? true, onTap: () => s.togglePoi(t.key)),
        ]),
        const SizedBox(height: 12),
        SegmentedButton<RouteMode>(
          segments: const [
            ButtonSegment(value: RouteMode.fast, label: Text('Fastest')),
            ButtonSegment(value: RouteMode.smooth, label: Text('Smoother ride')),
          ],
          selected: {s.mode},
          showSelectedIcon: false,
          onSelectionChanged: (v) => s.setMode(v.first),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: p.ink,
            selectedForegroundColor: p.panel,
            foregroundColor: p.muted,
            side: BorderSide(color: p.line),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(s.eta, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text(s.dist, style: TextStyle(fontSize: 13, color: p.muted)),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Row(children: [
            Text('Road roughness', style: muted),
            const SizedBox(width: 8),
            for (var i = 0; i < 5; i++)
              Container(
                width: 18,
                height: 8,
                margin: const EdgeInsets.only(right: 3),
                decoration: BoxDecoration(
                  color: i < s.roughness ? (s.mode == RouteMode.fast ? GG.red : GG.gold) : p.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('Dotted yellow lines are community routes. Tap the yellow badge for details. They are not official.',
              style: muted),
        ),
        Row(children: [
          Expanded(flex: 2, child: GoButton('Start navigation', onPressed: _go)),
          const SizedBox(width: 8),
          Expanded(child: LineButton('Share trip', big: true, onPressed: _share)),
        ]),
      ]),
    );
  }
}

class _Fab extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;
  final Color? iconColor, bg;
  final EdgeInsets margin;

  /// Optional word under the icon. Makes the button a bit bigger.
  final String? caption;
  const _Fab({
    this.caption,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    this.iconColor,
    this.bg,
    this.margin = const EdgeInsets.only(bottom: 8),
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: margin,
      child: Tooltip(
        message: label,
        child: Semantics(
          button: true,
          label: label,
          child: Material(
            color: bg ?? p.panel,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.line)),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: caption == null ? 44 : 60,
                height: caption == null ? 44 : 56,
                child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                  if (caption == null)
                    Icon(icon, size: 22, color: iconColor ?? p.ink)
                  else
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(icon, size: 22, color: iconColor ?? p.ink),
                      const SizedBox(height: 2),
                      Text(caption!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: p.ink)),
                    ]),
                  if (badge > 0)
                    Positioned(
                      top: -5,
                      right: -5,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(color: GG.red, borderRadius: BorderRadius.circular(9)),
                        alignment: Alignment.center,
                        child: Text('$badge',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _Chip(this.label, {required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: on ? p.ink : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: on ? p.ink : p.line)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: on ? p.panel : p.ink)),
        ),
      ),
    );
  }
}

class _Bulb extends StatelessWidget {
  final Color color;
  const _Bulb(this.color);
  @override
  Widget build(BuildContext context) =>
      Container(width: 4, height: 4, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
