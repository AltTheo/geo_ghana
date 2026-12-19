import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  final AppState s;
  const ProfileScreen({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget stat(String n, String label) => GGCard(
          margin: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(fontSize: 13, color: p.muted)),
          ]),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Align(alignment: Alignment.centerLeft, child: LineButton('Back', onPressed: () => Navigator.pop(context))),
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: DriverAvatar(color: s.avatarColor, size: 72, ring: false)),
          const SizedBox(height: 10),
          const Text('Demo driver', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Demo profile, not a real account.', style: TextStyle(fontSize: 13, color: p.muted)),
          const SizedBox(height: 16),
          GGCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Trust level: Building', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text('Reports other drivers confirm raise your trust level.', style: TextStyle(fontSize: 13, color: p.muted)),
            ]),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.9,
            children: [
              stat('12', 'Reports made'),
              stat('9', 'Confirmed by others'),
              stat('3', 'Routes recorded'),
              stat('5', 'Confirmations given'),
            ],
          ),
        ]),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final AppState s;
  const SettingsScreen({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: s,
          builder: (context, _) {
            final p = Palette.of(context);
            Widget row(String title, Widget trailing, [String? sub]) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        if (sub != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(sub, style: TextStyle(fontSize: 12, height: 1.35, color: p.muted)),
                          ),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    trailing,
                  ]),
                );
            Widget dropdown(String value, List<String> items, ValueChanged<String> onChanged) => DropdownButton<String>(
                  value: value,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(10),
                  items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
                  onChanged: (v) => v == null ? null : onChanged(v),
                );

            return ListView(padding: const EdgeInsets.all(16), children: [
              Align(alignment: Alignment.centerLeft, child: LineButton('Back', onPressed: () => Navigator.pop(context))),
              const SizedBox(height: 12),
              const Text('Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Row(children: [
                DriverAvatar(color: s.avatarColor, size: 72, ring: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Pick a character colour. Photo upload is in the web prototype but not in this Flutter sketch yet.',
                    style: TextStyle(fontSize: 12, height: 1.35, color: p.muted),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < avatarColors.length; i++)
                  Semantics(
                    button: true,
                    selected: s.avatar == i,
                    label: 'Avatar ${i + 1}',
                    child: GestureDetector(
                      onTap: () => s.update((x) => x.avatar = i),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: s.avatar == i ? GG.red : Colors.transparent, width: 3),
                        ),
                        child: DriverAvatar(color: avatarColors[i], size: 46, ring: false),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 6),
              row('Show my avatar on the map', Switch.adaptive(value: s.showMe, onChanged: (v) => s.update((x) => x.showMe = v)),
                  'When off, other drivers do not see your avatar.'),
              row('Voice directions', Switch.adaptive(value: !s.muted, onChanged: (_) => s.toggleMute()),
                  'Spoken directions while you drive.'),
              row('Dark mode', Switch.adaptive(value: s.isDark(context), onChanged: s.setDark), 'Easier on the eyes at night.'),
              row('Data saver', Switch.adaptive(value: s.dataSaver, onChanged: (v) => s.update((x) => x.dataSaver = v)),
                  'Stops map animations to save data and battery.'),
              row('Hide start and end of my routes',
                  Switch.adaptive(value: s.hideEnds, onChanged: (v) => s.update((x) => x.hideEnds = v)),
                  'Trims shared routes so they do not start at your home. Demo setting only.'),
              row('Speed units', dropdown(s.mph ? 'mph' : 'km/h', const ['km/h', 'mph'], (v) => s.update((x) => x.mph = v == 'mph'))),
              row(
                'Language',
                dropdown(s.language, languages, (v) {
                  s.update((x) => x.language = v);
                  if (v != 'English') toast(context, 'Only English works in this demo.');
                }),
              ),
              row('Offline map', LineButton('Download', onPressed: () => toast(context, 'Demo button. Nothing is downloaded.')),
                  'Use Accra without data.'),
            ]);
          },
        ),
      ),
    );
  }
}
