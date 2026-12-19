import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';

/// The map is drawn in the prototype's 360 x 520 coordinate space, with
/// extra land around it so it can be panned. World (0,0) sits at
/// [kWorldOrigin] inside a canvas of [kWorldSize].
const double kWorldOrigin = 130;
const Size kWorldSize = Size(620, 690);

Offset w(Offset p) => p.translate(kWorldOrigin, kWorldOrigin);

const _major = [
  [Offset(60, -130), Offset(60, 505)],
  [Offset(180, -130), Offset(180, 505)],
  [Offset(300, -130), Offset(300, 505)],
  [Offset(-130, 200), Offset(500, 200)],
  [Offset(-130, 300), Offset(500, 300)],
  [Offset(43, 505), Offset(466, -130)],
];
const _minorX = <double>[-60.0, 120, 240, 380, 450];
const _minorY = <double>[-60.0, 20, 110, 250, 470];
const _parks = [
  Rect.fromLTWH(196, 214, 84, 72),
  Rect.fromLTWH(-130, 210, 160, 80),
  Rect.fromLTWH(310, 40, 120, 90),
];

/// City blocks, generated once with the same seeded random as the prototype.
final List<Rect> _blocks = () {
  var seed = 7;
  double rnd() {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  }

  bool inPark(double x, double y) =>
      _parks.any((p) => x > p.left - 4 && x < p.right + 4 && y > p.top - 4 && y < p.bottom + 4);

  final out = <Rect>[];
  for (var x = -130.0; x < 500; x += 17) {
    for (var y = -130.0; y < 505; y += 13) {
      final cx = x + 8, cy = y + 6;
      if ((cx - 60).abs() < 12 || (cx - 180).abs() < 12 || (cx - 300).abs() < 12) continue;
      if ((cy - 200).abs() < 12 || (cy - 300).abs() < 12) continue;
      if (cy > 338 && cy < 432) continue; // lagoon
      if ((1.5 * cx + cy - 570).abs() / 1.803 < 14) continue; // diagonal road
      if (_minorX.any((v) => (cx - v).abs() < 6) || _minorY.any((v) => (cy - v).abs() < 6)) continue;
      if (inPark(cx, cy)) continue;
      if (rnd() < .18) continue;
      final bw = 9 + (rnd() * 6).roundToDouble(), bh = 7 + (rnd() * 5).roundToDouble();
      out.add(Rect.fromLTWH(x, y, bw, bh));
    }
  }
  return out;
}();

class MapPainter extends CustomPainter {
  final Palette p;
  final List<Offset> route;
  final Color routeColor;
  final Offset end;
  final List<CommunityRoute> communityRoutes;

  MapPainter({
    required this.p,
    required this.route,
    required this.routeColor,
    required this.end,
    required this.communityRoutes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(kWorldOrigin, kWorldOrigin);

    canvas.drawRect(const Rect.fromLTWH(-130, -130, 620, 690), Paint()..color = p.map);

    // Parks and blocks
    final park = Paint()..color = p.park;
    for (final r in _parks) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), park);
    }
    final block = Paint()..color = p.block;
    for (final r in _blocks) {
      canvas.drawRect(r, block);
    }

    // Minor roads
    final minor = Paint()
      ..color = p.road
      ..strokeWidth = 3;
    for (final x in _minorX) {
      canvas.drawLine(Offset(x, -130), Offset(x, 505), minor);
    }
    for (final y in _minorY) {
      canvas.drawLine(Offset(-130, y), Offset(500, y), minor);
    }

    // Sea
    final sea = Path()..moveTo(-130, 506);
    for (var x = -130.0; x <= 500; x += 10) {
      sea.lineTo(x, 506 + sin(x / 32) * 3);
    }
    sea
      ..lineTo(500, 560)
      ..lineTo(-130, 560)
      ..close();
    canvas.drawPath(sea, Paint()..color = p.sea);

    // Major roads
    _roads(canvas, _major, p.roadEdge, 12);
    _roads(canvas, _major, p.road, 9);

    // Odaw / Korle lagoon
    final lagoon = Path()
      ..moveTo(0, 380)
      ..cubicTo(80, 340, 140, 400, 230, 360)
      ..cubicTo(320, 320, 330, 330, 360, 350)
      ..lineTo(360, 400)
      ..cubicTo(320, 380, 250, 410, 200, 410)
      ..cubicTo(150, 410, 60, 430, 0, 430)
      ..close();
    canvas.drawPath(lagoon, Paint()..color = GG.blue.withValues(alpha: .22));

    // Primary roads (Ring Road and the diagonal)
    const primary = [
      [Offset(-130, 300), Offset(500, 300)],
      [Offset(43, 505), Offset(466, -130)],
    ];
    _roads(canvas, primary, GG.roadGoldEdge, 12);
    _roads(canvas, primary, GG.roadGold, 9);
    canvas.drawCircle(const Offset(180, 300), 15, Paint()..color = GG.roadGold);
    canvas.drawCircle(
        const Offset(180, 300),
        15,
        Paint()
          ..color = GG.roadGoldEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.drawCircle(const Offset(180, 300), 6, Paint()..color = p.park);

    // Labels
    _label(canvas, 'Ring Road', const Offset(262, 294), center: true);
    _label(canvas, 'Kaneshie Interchange', const Offset(124, 292), center: true);
    _label(canvas, 'Kaneshie', const Offset(72, 460));
    _label(canvas, 'Lapaz', const Offset(68, 150));
    _label(canvas, 'Mataheko', const Offset(310, 330));
    _label(canvas, 'Osu Oxford St', const Offset(240, 188));
    _label(canvas, 'Independence Sq', const Offset(238, 254), center: true);
    _label(canvas, 'Odaw / Korle Lagoon', const Offset(232, 388), center: true, water: true);
    _label(canvas, 'Gulf of Guinea', const Offset(180, 530), center: true, water: true);

    // Flooded segment
    canvas.drawLine(
      const Offset(60, 372),
      const Offset(60, 420),
      Paint()
        ..color = GG.blue.withValues(alpha: .85)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    // Active route
    canvas.drawPath(
      _poly(route),
      Paint()
        ..color = routeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Community routes: dotted gold lines
    final dot = Paint()..color = GG.gold;
    for (final r in communityRoutes) {
      for (final metric in _poly(r.path).computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 10) {
          final t = metric.getTangentForOffset(d);
          if (t != null) canvas.drawCircle(t.position, 2.8, dot);
        }
      }
    }

    // Destination pin
    canvas.drawCircle(end, 8, Paint()..color = GG.red);
    canvas.drawCircle(
        end,
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);

    canvas.restore();
  }

  void _roads(Canvas c, List<List<Offset>> lines, Color color, double width) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final l in lines) {
      c.drawLine(l[0], l[1], paint);
    }
  }

  void _label(Canvas c, String text, Offset at, {bool center = false, bool water = false}) {
    TextPainter tp(Paint? stroke) => TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              fontStyle: water ? FontStyle.italic : FontStyle.normal,
              color: stroke == null ? (water ? GG.blue : p.muted) : null,
              foreground: stroke,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
    final halo = tp(Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..color = p.map);
    final fill = tp(null);
    final o = Offset(center ? at.dx - fill.width / 2 : at.dx, at.dy - fill.height + 2);
    halo.paint(c, o);
    fill.paint(c, o);
  }

  @override
  bool shouldRepaint(MapPainter old) =>
      old.p != p ||
      old.route != route ||
      old.routeColor != routeColor ||
      old.end != end ||
      old.communityRoutes.length != communityRoutes.length;
}

Path _poly(List<Offset> pts) {
  final path = Path();
  if (pts.isEmpty) return path;
  path.moveTo(pts.first.dx, pts.first.dy);
  for (final q in pts.skip(1)) {
    path.lineTo(q.dx, q.dy);
  }
  return path;
}

/// Point halfway along a polyline, used to place a tap target on a route.
Offset midpoint(List<Offset> pts) {
  final metric = _poly(pts).computeMetrics().first;
  return metric.getTangentForOffset(metric.length / 2)!.position;
}

/// Small map used on the Route discovery cards.
class MiniRoutePainter extends CustomPainter {
  final Palette p;
  final List<Offset> path;
  MiniRoutePainter(this.p, this.path);

  @override
  void paint(Canvas canvas, Size size) {
    final xs = path.map((e) => e.dx), ys = path.map((e) => e.dy);
    final bounds = Rect.fromLTRB(xs.reduce(min), ys.reduce(min), xs.reduce(max), ys.reduce(max)).inflate(45);
    final s = min(size.width / bounds.width, size.height / bounds.height);
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)));
    canvas.drawRect(Offset.zero & size, Paint()..color = p.map);
    canvas.translate(
      (size.width - bounds.width * s) / 2 - bounds.left * s,
      (size.height - bounds.height * s) / 2 - bounds.top * s,
    );
    canvas.scale(s);
    for (final pair in [(p.roadEdge, 12.0), (p.road, 9.0)]) {
      final paint = Paint()
        ..color = pair.$1
        ..strokeWidth = pair.$2
        ..strokeCap = StrokeCap.round;
      for (final l in _major) {
        canvas.drawLine(l[0], l[1], paint);
      }
    }
    final line = _poly(path);
    canvas.drawPath(
        line,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        line,
        Paint()
          ..color = GG.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round);
    for (final (pt, c) in [(path.first, GG.green), (path.last, GG.red)]) {
      canvas.drawCircle(pt, 7, Paint()..color = c);
      canvas.drawCircle(
          pt,
          7,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
    }
  }

  @override
  bool shouldRepaint(MiniRoutePainter old) => old.path != path || old.p != p;
}
