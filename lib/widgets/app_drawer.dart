import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../screens/profile_settings.dart';
import '../state.dart';
import '../theme.dart';
import 'common.dart';

/// Side menu: a frosted, slightly see-through panel in the app's colours.
class AppDrawer extends StatelessWidget {
  final AppState s;
  const AppDrawer({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final dark = s.isDark(context);
    const radius = BorderRadius.horizontal(right: Radius.circular(28));

    void open(Widget page) {
      Navigator.pop(context);
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    }

    void notBuilt(String n) {
      Navigator.pop(context);
      toast(context, '$n is not built in this demo yet.');
    }

    return Drawer(
      width: MediaQuery.sizeOf(context).width * .8,
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            // Slight transparency: the map shows through, blurred.
            color: p.panel.withValues(alpha: dark ? .80 : .84),
            borderRadius: radius,
            border: Border(right: BorderSide(color: p.line.withValues(alpha: .8))),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _header(context, p, () => open(ProfileScreen(s: s))),
                const SizedBox(height: 18),
                _MenuItem(
                  icon: Icons.person_outline,
                  color: GG.red,
                  label: 'Profile',
                  onTap: () => open(ProfileScreen(s: s)),
                ),
                _MenuItem(
                  icon: Icons.tune,
                  color: GG.green,
                  label: 'Settings',
                  onTap: () => open(SettingsScreen(s: s)),
                ),
                _MenuItem(
                  icon: Icons.event_note_outlined,
                  color: GG.blue,
                  label: 'Plan a drive',
                  onTap: () => notBuilt('Plan a drive'),
                ),
                _MenuItem(
                  icon: Icons.inbox_outlined,
                  color: const Color(0xFFC98A00),
                  label: 'Inbox',
                  onTap: () => notBuilt('Inbox'),
                ),
                _MenuItem(
                  icon: Icons.help_outline,
                  color: const Color(0xFF7A3B9A),
                  label: 'Help and feedback',
                  onTap: () => notBuilt('Help and feedback'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: p.line),
                ),
                _MenuItem(
                  icon: dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: p.ink,
                  label: 'Dark mode',
                  onTap: () => s.setDark(!dark),
                  trailing: Switch.adaptive(value: dark, onChanged: s.setDark),
                ),
                const Spacer(),
                _footer(p),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, Palette p, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [GG.red, GG.red.withValues(alpha: .82)],
            ),
          ),
          child: Row(children: [
            DriverAvatar(color: s.avatarColor, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text(
                  'Geo Ghana',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.1),
                ),
                const SizedBox(height: 2),
                Text(
                  'Demo driver · Trust: Building',
                  style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ]),
            ),
            Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: .85)),
          ]),
        ),
      ),
    );
  }

  Widget _footer(Palette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: GG.gold.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        const Icon(Icons.science_outlined, size: 18, color: Color(0xFF9A6E00)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Demo data, not live. Nothing here is a real report.',
            style: TextStyle(fontSize: 12, height: 1.3, color: p.ink),
          ),
        ),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  const _MenuItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: GG.red.withValues(alpha: .10),
          highlightColor: GG.red.withValues(alpha: .06),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
              ),
              trailing ?? Icon(Icons.chevron_right, size: 20, color: p.muted),
            ]),
          ),
        ),
      ),
    );
  }
}
