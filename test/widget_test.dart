import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:geo_ghana/main.dart';
import 'package:geo_ghana/state.dart';

void main() {
  testWidgets('app opens on the map and tabs switch', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState()..dataSaver = true; // no endless animation in tests
    await tester.pumpWidget(GeoGhanaApp(state: state, showIntro: false));
    await tester.pump();

    expect(find.text('Kaneshie Market Rd'), findsOneWidget);

    await tester.tap(find.text('Report'));
    await tester.pump();
    expect(find.text('Report a problem'), findsOneWidget);

    await tester.tap(find.text('Flooded road'));
    await tester.pump();
    expect(state.tab, 0);
    expect(state.alerts.first.title, 'Flooded road (your report)');

    await tester.tap(find.text('Routes'));
    await tester.pump();
    expect(find.text('Route discovery'), findsOneWidget);
    expect(find.text('Behind Kaneshie station'), findsOneWidget);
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
