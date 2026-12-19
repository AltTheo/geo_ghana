import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_ghana/main.dart';
import 'package:geo_ghana/state.dart';

void main() {
  testWidgets('app opens on the map; Report and Routes open from map buttons', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState()..dataSaver = true; // no endless animation in tests
    await tester.pumpWidget(GeoGhanaApp(state: state, showIntro: false));
    await tester.pump();

    expect(find.text('Kaneshie Market Rd'), findsOneWidget);

    // Report button on the map opens the Report page.
    await tester.tap(find.byTooltip('Report a problem'));
    await tester.pumpAndSettle();
    expect(find.text('Report a problem'), findsWidgets);

    // Reporting drops it on the map and returns there.
    await tester.tap(find.text('Flooded road'));
    await tester.pumpAndSettle();
    expect(find.text('Kaneshie Market Rd'), findsOneWidget);
    expect(state.alerts.first.title, 'Flooded road (your report)');

    // Routes button opens Route discovery; Back to map closes it.
    await tester.tap(find.byTooltip('Route discovery'));
    await tester.pumpAndSettle();
    expect(find.text('Route discovery'), findsWidgets);
    expect(find.text('Behind Kaneshie station'), findsOneWidget);
    await tester.tap(find.text('Back to map'));
    await tester.pumpAndSettle();
    expect(find.text('Kaneshie Market Rd'), findsOneWidget);
  });

  test('route planning gives an ETA for every demo place', () {
    for (final p in places) {
      final plan = planTo(p.pos);
      expect(plan.fastEta, endsWith('min'));
      expect(plan.fast.first, me);
      expect(plan.fast.last, p.pos);
    }
  });
}
