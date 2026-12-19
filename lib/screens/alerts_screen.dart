import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AlertsScreen extends StatelessWidget {
  final AppState s;
  const AlertsScreen({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) {
            final p = Palette.of(context);
            final dark = s.isDark(context);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: LineButton('Back to map', onPressed: () => Navigator.pop(context)),
                ),
                const SizedBox(height: 14),
                const PageHeader(
                  'Alerts near you',
                  'Warnings are confirmed by other drivers before everyone sees them.',
                ),
                for (final a in s.alerts)
                  GGCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tag(a.label, bg: tagBg(a.kind), fg: tagFg(a.kind, dark)),
                      Text(a.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        a.note ??
                            (a.confirms >= 3
                                ? 'Confirmed by ${a.confirms} drivers'
                                : 'Waiting on ${3 - a.confirms} more confirmations'),
                        style: TextStyle(fontSize: 13, height: 1.4, color: p.muted),
                      ),
                      if (a.confirmable) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: a.confirms < 3
                                ? LineButton('I can confirm this', onPressed: () => toast(context, s.confirmAlert(a)))
                                : LineButton('It has cleared', onPressed: () {
                                    s.clearAlert(a);
                                    toast(context, 'Thanks. Marked as cleared.');
                                  }),
                          ),
                          if (a.canCallPolice) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: LineButton(
                                'Call police',
                                onPressed: () => toast(
                                  context,
                                  'In the real app this would call the police emergency line. Nothing is dialled in the demo.',
                                ),
                              ),
                            ),
                          ],
                        ]),
                      ],
                    ]),
                  ),
                if (s.alerts.isEmpty)
                  Text('No alerts near you right now.', style: TextStyle(fontSize: 13, color: p.muted)),
              ],
            );
          },
        ),
      ),
    );
  }
}
