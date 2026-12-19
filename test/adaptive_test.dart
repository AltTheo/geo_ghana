import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActionSheet, CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_ghana/widgets/adaptive.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(TargetPlatform platform, void Function(BuildContext) onTap) => MaterialApp(
      theme: ThemeData(platform: platform),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(onPressed: () => onTap(context), child: const Text('open')),
        ),
      ),
    );

void main() {
  for (final (platform, apple) in [(TargetPlatform.iOS, true), (TargetPlatform.android, false)]) {
    testWidgets('action sheet on ${platform.name} is ${apple ? 'Cupertino' : 'Material'}', (tester) async {
      var pressed = false;
      await tester.pumpWidget(_host(platform, (c) {
        showActionSheet(c,
            title: 'Title',
            message: 'Message',
            actions: [SheetAction('Do it', primary: true, onPressed: () => pressed = true)],
            cancelLabel: 'Close');
      }));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoActionSheet), apple ? findsOneWidget : findsNothing);
      expect(find.byType(BottomSheet), apple ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Do it'));
      await tester.pumpAndSettle();
      expect(pressed, isTrue);
      expect(find.text('Title'), findsNothing);
    });

    testWidgets('dialog on ${platform.name} is ${apple ? 'Cupertino' : 'Material'}', (tester) async {
      await tester.pumpWidget(_host(platform, (c) {
        showAppDialog(c, title: 'Hello', message: 'Body', actions: const [SheetAction('Got it', primary: true)]);
      }));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), apple ? findsOneWidget : findsNothing);
      expect(find.byType(AlertDialog), apple ? findsNothing : findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsNothing);
    });
  }
}
