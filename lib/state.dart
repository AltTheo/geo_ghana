import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

// All data in this file is made up for the demo. Nothing is live.

// ---------------------------------------------------------------- models

class HazardType {
  final String key, name;
  final Color color;
  final IconData icon;
  const HazardType(this.key, this.name, this.color, this.icon);
}

const hazardTypes = [
  HazardType('closed', 'Road closed', Color(0xFFB8452B), Icons.remove),
  HazardType('broken', 'Broken down vehicle', Color(0xFFC98A00), Icons.car_crash_outlined),
  HazardType('police', 'Police', Color(0xFF34408F), Icons.local_police_outlined),
  HazardType('caution', 'Caution area', Color(0xFF7A3B9A), Icons.warning_amber_rounded),
  HazardType('flood', 'Flooded road', Color(0xFF2F7FD1), Icons.water),
  HazardType('rough', 'Rough road or pothole', Color(0xFF8A5A2B), Icons.ssid_chart),
  HazardType('incident', 'Accident or incident', Color(0xFFD9531E), Icons.priority_high),
  HazardType('light', 'Streetlight out', Color(0xFF6B6F75), Icons.lightbulb_outline),
  HazardType('signal', 'Broken traffic light', Color(0xFF0F7C7C), Icons.traffic_outlined),
];

HazardType hazardType(String key) => hazardTypes.firstWhere((t) => t.key == key);

class Hazard {
  final HazardType type;
  final Offset pos;
  int confirms;
  final String age;
  Hazard(this.type, this.pos, this.confirms, this.age);
  bool get pending => confirms < 3;
}

class Place {
  final String name;
  final Offset pos;
  const Place(this.name, this.pos);
}

class CommunityRoute {
  final String name, detail, dest;
  final List<Offset> path;
  int drivers;
  CommunityRoute(this.name, this.detail, this.drivers, this.path, this.dest);
  bool get isCommunity => drivers >= 2;
  bool get inReview => drivers >= 5;
}

enum AlertKind { flood, safety, live, night }

class AlertItem {
  final AlertKind kind;
  final String label, title;
  final String? note;
  final bool canCallPolice;
  int confirms;
  AlertItem({
    required this.kind,
    required this.label,
    required this.title,
    this.confirms = 0,
    this.note,
    this.canCallPolice = false,
  });
  bool get confirmable => kind != AlertKind.night;
}

class PoiType {
  final String key, name, short;
  final Color color;
  final IconData icon;
  const PoiType(this.key, this.name, this.short, this.color, this.icon);
}

const poiTypes = [
  PoiType('fuel', 'Fuel station', 'Fuel', Color(0xFFD35400), Icons.local_gas_station_outlined),
  PoiType('mechanic', 'Mechanic', 'Mechanic', Color(0xFF5B6770), Icons.build_outlined),
  PoiType('vulc', 'Vulcaniser (tyre repair)', 'Vulcaniser', Color(0xFF3D3D3D), Icons.tire_repair),
  PoiType('wash', 'Car wash', 'Car wash', Color(0xFF1F9BD1), Icons.local_car_wash_outlined),
  PoiType('police', 'Police station', 'Police', Color(0xFF1D3F8A), Icons.local_police_outlined),
  PoiType('fire', 'Fire station', 'Fire', Color(0xFFC0392B), Icons.local_fire_department_outlined),
  PoiType('hosp', 'Hospital', 'Hospital', Color(0xFF1F8A5B), Icons.local_hospital_outlined),
];

class Poi {
  final PoiType type;
  final Offset pos;
  const Poi(this.type, this.pos);
}

class MovingDriver {
  final String letter;
  final Color color;
  final Offset a, b;
  final double speed, phase;
  const MovingDriver(this.letter, this.color, this.a, this.b, this.speed, this.phase);

  /// Position at animation value [t] (0..1), ping-ponging between a and b.
  Offset at(double t) {
    final v = (phase + t * speed) % 1;
    final k = v < .5 ? v * 2 : 2 - v * 2;
    return Offset.lerp(a, b, k)!;
  }
}

enum RouteMode { fast, smooth }

class RoutePlan {
  final List<Offset> fast, smooth;
  final String fastEta, fastDist, smoothEta, smoothDist;
  const RoutePlan(this.fast, this.smooth, this.fastEta, this.fastDist, this.smoothEta, this.smoothDist);
}

// ---------------------------------------------------------------- seed data

/// Where "you" are on the map (Kaneshie Market Rd).
const me = Offset(60, 440);

const places = [
  Place('Osu Oxford Street', Offset(300, 200)),
  Place('Lapaz Market', Offset(60, 150)),
  Place('Mataheko Junction', Offset(300, 300)),
  Place('Nkrumah Circle', Offset(180, 200)),
  Place('Accra Mall', Offset(300, 130)),
  Place('Labadi Beach', Offset(300, 470)),
  Place('Makola Market', Offset(180, 380)),
  Place('Kotoka Airport', Offset(180, 110)),
];

PoiType poiType(String key) => poiTypes.firstWhere((t) => t.key == key);

final pois = [
  Poi(poiType('fuel'), const Offset(222, 322)),
  Poi(poiType('fuel'), const Offset(130, 176)),
  Poi(poiType('mechanic'), const Offset(92, 278)),
  Poi(poiType('vulc'), const Offset(272, 322)),
  Poi(poiType('wash'), const Offset(150, 226)),
  Poi(poiType('police'), const Offset(212, 176)),
  Poi(poiType('police'), const Offset(240, 454)),
  Poi(poiType('fire'), const Offset(330, 240)),
  Poi(poiType('hosp'), const Offset(330, 312)),
];

const trafficLights = [Offset(60, 300), Offset(180, 300), Offset(300, 300), Offset(300, 200), Offset(60, 200)];

const movingDrivers = [
  MovingDriver('K', Color(0xFF1F7A4D), Offset(60, 250), Offset(60, 330), 2.6, .1),
  MovingDriver('A', Color(0xFF2F7FD1), Offset(90, 300), Offset(260, 300), 2.0, .5),
  MovingDriver('E', Color(0xFF7A3B9A), Offset(180, 140), Offset(180, 270), 3.3, .8),
  MovingDriver('S', Color(0xFFC98A00), Offset(300, 140), Offset(300, 260), 2.3, .3),
  MovingDriver('N', Color(0xFFB8452B), Offset(80, 200), Offset(290, 200), 1.7, .65),
];

const avatarColors = [
  Color(0xFF1F7A4D),
  Color(0xFF2F7FD1),
  Color(0xFF7A3B9A),
  Color(0xFFC98A00),
  Color(0xFFB8452B),
  Color(0xFF0F7C7C),
];

const languages = ['English', 'Twi', 'Ga', 'Ewe', 'Hausa'];

// ---------------------------------------------------------------- routing

List<Offset> _clean(List<Offset> pts) {
  final out = <Offset>[];
  for (final p in pts) {
    if (out.isEmpty || out.last != p) out.add(p);
  }
  return out;
}

double pathLength(List<Offset> pts) {
  var l = 0.0;
  for (var i = 1; i < pts.length; i++) {
    l += (pts[i] - pts[i - 1]).distance;
  }
  return l;
}

/// Same fake routing as the prototype: an L-shaped "fastest" route and a
/// detour "smoother" route, with distances scaled to look like Accra.
RoutePlan planTo(Offset p) {
  final yr = p.dy <= 250 ? 200.0 : 300.0;
  final fast = _clean([me, Offset(60, yr), Offset(p.dx, yr), p]);
  final smooth = p.dy > 300
      ? _clean([me, Offset(p.dx, 440), p])
      : _clean([me, const Offset(180, 440), Offset(180, yr), Offset(p.dx, yr), p]);
  final fk = pathLength(fast) * 13 / 1000;
  final sk = pathLength(smooth) * 13 / 1000;
  final fm = max(2, (fk / 19.6 * 60).round());
  return RoutePlan(
    fast,
    smooth,
    '$fm min',
    '${fk.toStringAsFixed(1)} km',
    '${fm + 3} min',
    '${sk.toStringAsFixed(1)} km',
  );
}

// ---------------------------------------------------------------- app state

class AppState extends ChangeNotifier {
  AppState() {
    _plan = planTo(places.first.pos);
  }

  final _rnd = Random();

  // Navigation
  int tab = 0;
  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  // Destination and route
  String dest = places.first.name;
  RouteMode mode = RouteMode.fast;
  late RoutePlan _plan;
  RoutePlan get plan => _plan;
  Place get destPlace => places.firstWhere((p) => p.name == dest);

  void setDest(String name) {
    dest = name;
    _plan = planTo(destPlace.pos);
    notifyListeners();
  }

  void setMode(RouteMode m) {
    mode = m;
    notifyListeners();
  }

  String get eta => mode == RouteMode.fast ? plan.fastEta : plan.smoothEta;
  String get dist => mode == RouteMode.fast ? plan.fastDist : plan.smoothDist;
  int get roughness => mode == RouteMode.fast ? 4 : 2;

  // Map layers
  bool bannerVisible = true;
  void setBanner(bool v) {
    bannerVisible = v;
    notifyListeners();
  }

  final poiOn = {for (final t in poiTypes) t.key: true};
  void togglePoi(String key) {
    poiOn[key] = !(poiOn[key] ?? true);
    notifyListeners();
  }

  final hazards = <Hazard>[
    Hazard(hazardType('closed'), const Offset(240, 200), 3, '12 min ago'),
    Hazard(hazardType('broken'), const Offset(120, 300), 2, '4 min ago'),
    Hazard(hazardType('police'), const Offset(300, 260), 2, '9 min ago'),
    Hazard(hazardType('caution'), const Offset(60, 160), 3, '2 hours ago'),
    Hazard(hazardType('rough'), const Offset(180, 380), 4, '1 day ago'),
    Hazard(hazardType('incident'), const Offset(240, 300), 2, '6 min ago'),
    Hazard(hazardType('signal'), const Offset(180, 200), 3, '30 min ago'),
  ];

  void confirmHazard(Hazard h) {
    h.confirms++;
    notifyListeners();
  }

  void clearHazard(Hazard h) {
    hazards.remove(h);
    notifyListeners();
  }

  /// Drops a new pending report on the map. Returns the message to show.
  String report(HazardType t) {
    final pos = Offset(70 + _rnd.nextInt(220).toDouble(), 130 + _rnd.nextInt(160).toDouble());
    hazards.add(Hazard(t, pos, 0, 'just now'));
    if (t.key == 'flood' || t.key == 'caution') {
      alerts.insert(
        0,
        AlertItem(
          kind: t.key == 'flood' ? AlertKind.flood : AlertKind.safety,
          label: t.key == 'flood' ? 'Flood' : 'Safety flag',
          title: '${t.name} (your report)',
        ),
      );
    }
    tab = 0;
    notifyListeners();
    return t.key == 'caution'
        ? 'Caution area reported. It shows to others after 3 drivers confirm.'
        : '${t.name} reported. It stays pending until another driver confirms.';
  }

  // Community routes
  final routes = <CommunityRoute>[
    CommunityRoute('Behind Kaneshie station', 'Saves about 6 min at rush hour. Unpaved for 300 m.', 2,
        const [Offset(60, 440), Offset(110, 390), Offset(110, 340), Offset(180, 300)], 'Osu Oxford Street'),
    CommunityRoute('Mataheko back road', 'Avoids Mataheko junction. Rough surface.', 1,
        const [Offset(180, 200), Offset(240, 240), Offset(300, 300)], 'Mataheko Junction'),
    CommunityRoute('Lapaz market bypass', 'Cuts 9 min. Passes a school, so slow down.', 5,
        const [Offset(180, 300), Offset(230, 260), Offset(300, 200)], 'Lapaz Market'),
  ];

  List<CommunityRoute> get routesForDest => routes.where((r) => r.dest == dest).toList();
  List<CommunityRoute> get mapRoutes => routesForDest.where((r) => r.isCommunity).toList();

  String? droveThisToo(CommunityRoute r) {
    r.drivers++;
    notifyListeners();
    if (r.drivers == 2) return 'Now shown to drivers as a community route, with a warning.';
    if (r.drivers == 5) return 'Enough confirmations. Sent to the Geo Ghana team for review.';
    return 'Thanks. Your drive was added.';
  }

  bool recording = false;
  String toggleRecording() {
    recording = !recording;
    if (!recording) {
      routes.insert(
        0,
        CommunityRoute('New route (your drive)', 'Saved. It stays private until a second driver records a similar route.', 1,
            const [Offset(60, 300), Offset(120, 250), Offset(180, 200)], dest),
      );
    }
    notifyListeners();
    return recording ? 'Recording. Drive the route as normal.' : 'Route saved as unconfirmed.';
  }

  // Alerts
  final alerts = <AlertItem>[
    AlertItem(kind: AlertKind.flood, label: 'Flood', title: 'Odaw crossing, Kaneshie', confirms: 4),
    AlertItem(
      kind: AlertKind.live,
      label: 'Live incident, expires in 1 h 40 min',
      title: 'Safety incident reported on Ring Road',
      confirms: 1,
      canCallPolice: true,
    ),
    AlertItem(
      kind: AlertKind.night,
      label: 'Night area, 7pm to 5am',
      title: 'No streetlights, rough road, isolated',
      note: 'Source: [CONFIRMING AUTHORITY]. Shown at night only.',
    ),
  ];

  String confirmAlert(AlertItem a) {
    a.confirms++;
    notifyListeners();
    return a.confirms >= 3 ? 'Confirmed. Now visible to all drivers.' : 'Thanks. Confirmation added.';
  }

  void clearAlert(AlertItem a) {
    alerts.remove(a);
    notifyListeners();
  }

  // Driving
  bool driving = false;
  bool muted = false;
  void startNav() {
    driving = true;
    notifyListeners();
  }

  void toggleMute() {
    muted = !muted;
    notifyListeners();
  }

  // Settings
  ThemeMode themeMode = ThemeMode.system;
  bool showMe = true, dataSaver = false, hideEnds = true, mph = false;
  int avatar = 0;
  String language = 'English';

  void update(void Function(AppState s) change) {
    change(this);
    notifyListeners();
  }

  bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  void setDark(bool on) {
    themeMode = on ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Color get avatarColor => avatarColors[avatar % avatarColors.length];
}

/// Small colour helper for tags.
Color tagBg(AlertKind k) => switch (k) {
      AlertKind.flood => GG.blue.withValues(alpha: .18),
      AlertKind.night => const Color(0xFF7A3B9A).withValues(alpha: .18),
      _ => GG.gold.withValues(alpha: .25),
    };

Color tagFg(AlertKind k, bool dark) => switch (k) {
      AlertKind.flood => GG.blue,
      AlertKind.night => dark ? const Color(0xFFC9A4DD) : const Color(0xFF7A3B9A),
      _ => dark ? GG.gold : const Color(0xFF9A6E00),
    };
