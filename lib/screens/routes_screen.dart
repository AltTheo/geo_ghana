import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/map_painter.dart';

class RoutesScreen extends StatefulWidget {
  final AppState s;
  const RoutesScreen({super.key, required this.s});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final _open = <CommunityRoute>{};

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final p = Palette.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: LineButton('Back to map', onPressed: () => Navigator.pop(context)),
              ),
              const SizedBox(height: 14),
              PageHeader(
                'Route discovery',
                'Kaneshie Market to ${s.dest}. Only routes on this journey show.\n\n'
                    'Tap the record button on the map while you drive a shortcut. Once a second driver records a '
                    'similar route, other drivers see it with a warning. After several confirmations, the Geo Ghana '
                    'team reviews it.',
              ),
              if (s.routesForDest.isEmpty)
                Text('No driver reports for this journey yet.', style: TextStyle(fontSize: 13, color: p.muted)),
              for (final r in s.routesForDest) _card(context, r, p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, CommunityRoute r, Palette p) {
    final open = _open.contains(r);
    return GGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          r.inReview
              ? Tag.ok('With Geo Ghana team for review')
              : Tag.pending(r.isCommunity ? 'Community route, not official' : 'Recorded, 1 driver', context),
          Text(r.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(r.detail, style: TextStyle(fontSize: 13, height: 1.4, color: p.muted)),
          const SizedBox(height: 8),
          if (r.isCommunity) const CommunityWarning(),
          // "Route driven" expander with a mini map
          Material(
            color: p.bg,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => open ? _open.remove(r) : _open.add(r)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  children: [
                    const Text('Route driven', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const Spacer(),
                    AnimatedRotation(
                      turns: open ? .5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.expand_more, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(painter: MiniRoutePainter(p, r.path)),
            ),
            const SizedBox(height: 6),
            Text(
              'Green is the start, red is the end. About ${((pathLength(r.path) * 5 / 10).round() * 10)} m, '
              'driven by ${r.drivers} ${r.drivers == 1 ? 'driver' : 'drivers'}. Demo route.',
              style: TextStyle(fontSize: 12, color: p.muted),
            ),
          ],
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (r.drivers / 5).clamp(0, 1),
              minHeight: 6,
              backgroundColor: p.line,
              color: r.inReview ? GG.green : GG.gold,
            ),
          ),
          if (!r.inReview) ...[
            const SizedBox(height: 8),
            LineButton(
              'I drove this too',
              onPressed: () {
                final msg = widget.s.droveThisToo(r);
                if (msg != null) toast(context, msg);
              },
            ),
          ],
        ],
      ),
    );
  }
}
