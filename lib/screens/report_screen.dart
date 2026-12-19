import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ReportScreen extends StatelessWidget {
  final AppState s;
  const ReportScreen({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: LineButton('Back to map', onPressed: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 14),
            const PageHeader(
              'Report a problem',
              'Tap a problem. It drops on the map at your location and waits for other drivers to confirm or clear it.',
            ),
            // Rows of three that size to their content, so the note below sits
            // close to the last row and long labels never get cut off.
            for (var i = 0; i < hazardTypes.length; i += 3)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = i; j < i + 3; j++)
                      Expanded(
                        child: j < hazardTypes.length ? _ReportButton(s: s, type: hazardTypes[j]) : const SizedBox(),
                      ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.line),
              ),
              child: Text(
                'Live incidents expire by themselves after 1 to 2 hours. '
                'Caution areas only show after several drivers confirm.',
                style: TextStyle(fontSize: 13, height: 1.4, color: p.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportButton extends StatelessWidget {
  final AppState s;
  final HazardType type;
  const _ReportButton({required this.s, required this.type});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () {
      // Drop the report, go back to the map, and confirm there.
      final message = s.report(type);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      toastOn(messenger, message, icon: Icons.check_circle_outline);
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        children: [
          HazardPin(type, size: 56, ring: false),
          const SizedBox(height: 8),
          Text(
            type.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.25),
          ),
        ],
      ),
    ),
  );
}
