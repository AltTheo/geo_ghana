import 'package:flutter_test/flutter_test.dart';
import 'package:geo_ghana/main.dart';
import 'package:geo_ghana/state.dart';

void main() {
  testWidgets('GG_PAGE=report opens the Report page over the map', (tester) async {
    await tester.pumpWidget(GeoGhanaApp(state: AppState()..dataSaver = true, showIntro: false, startPage: 'report'));
    await tester.pumpAndSettle();
    expect(find.text('Back to map'), findsOneWidget);
    expect(find.text('Flooded road'), findsOneWidget);
  });
}
