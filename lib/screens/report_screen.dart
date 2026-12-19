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
    return SafeArea(
      bottom: false,
      child: ListView(
        // Bottom padding includes the floating nav bar (Scaffold.extendBody).
        padding: EdgeInsets.fromLTRB(16, 24, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          const PageHeader(
            'Report a problem',
            'Tap a problem. It drops on the map at your location and waits for other drivers to confirm or clear it.',
          ),
          GridView(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 8,
              mainAxisExtent: 124,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final t in hazardTypes)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => toast(context, s.report(t)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      HazardPin(t, size: 56, ring: false),
                      const SizedBox(height: 8),
                      Text(
                        t.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.25),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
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
    );
  }
}
