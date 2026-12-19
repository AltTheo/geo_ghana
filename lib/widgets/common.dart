import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';

/// Round hazard marker: coloured circle, white ring, white glyph.
class HazardPin extends StatelessWidget {
  final HazardType type;
  final double size;
  final bool ring;
  const HazardPin(this.type, {super.key, this.size = 28, this.ring = true});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: type.color,
          shape: BoxShape.circle,
          border: ring ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: ring ? const [BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1))] : null,
        ),
        child: Icon(type.icon, color: Colors.white, size: size * .5),
      );
}

/// Square-ish service marker (fuel, mechanic...).
class PoiPin extends StatelessWidget {
  final PoiType type;
  const PoiPin(this.type, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: type.color,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(type.icon, color: Colors.white, size: 13),
      );
}

/// Driver avatar: coloured circle with a face, or a letter.
class DriverAvatar extends StatelessWidget {
  final Color color;
  final String? letter;
  final double size;
  final bool ring;
  const DriverAvatar({super.key, required this.color, this.letter, this.size = 26, this.ring = true});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: ring ? Border.all(color: Colors.white, width: 3) : null,
        ),
        alignment: Alignment.center,
        child: letter != null
            ? Text(letter!, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * .38))
            : Icon(Icons.face, color: Colors.white, size: size * .62),
      );
}

class Tag extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const Tag(this.text, {super.key, required this.bg, required this.fg});

  factory Tag.pending(String text, BuildContext context) => Tag(
        text,
        bg: GG.gold.withValues(alpha: .25),
        fg: Theme.of(context).brightness == Brightness.dark ? GG.gold : const Color(0xFF9A6E00),
      );
  factory Tag.ok(String text) => Tag(text, bg: GG.green.withValues(alpha: .18), fg: GG.green);

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class GGCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets margin;
  const GGCard({super.key, required this.child, this.margin = const EdgeInsets.only(bottom: 10)});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: margin,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Palette.of(context).line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      );
}

/// Green, bold primary button ("Start navigation").
class GoButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  const GoButton(this.label, {super.key, required this.onPressed, this.color = GG.green});

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        child: Text(label, textAlign: TextAlign.center),
      );
}

/// Outlined secondary button.
class LineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool big;
  const LineButton(this.label, {super.key, required this.onPressed, this.big = false});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.line),
        padding: EdgeInsets.symmetric(vertical: big ? 14 : 8, horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: big ? 15 : 13),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// Yellow "this route is not official" warning used on routes.
class CommunityWarning extends StatelessWidget {
  const CommunityWarning({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: GG.gold.withValues(alpha: .2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Other drivers say they have used this route. It is not official. '
          'We can’t guarantee it is safe or that the road is in good condition.',
          style: TextStyle(fontSize: 13, height: 1.4, color: Palette.of(context).ink),
        ),
      );
}

/// Bottom sheet with the prototype's look. [builder] gets the sheet context
/// so buttons can close it.
Future<T?> showGGSheet<T>(BuildContext context, Widget Function(BuildContext sheet) builder) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Palette.of(context).panel,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [builder(sheet)],
        ),
      ),
    ),
  );
}

class SheetTitle extends StatelessWidget {
  final String text;
  const SheetTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );
}

class SheetBody extends StatelessWidget {
  final String text;
  const SheetBody(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(text, style: TextStyle(fontSize: 13, height: 1.45, color: Palette.of(context).muted)),
      );
}

/// Page heading + grey subtitle used by Report, Routes and Alerts.
class PageHeader extends StatelessWidget {
  final String title, subtitle;
  const PageHeader(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(fontSize: 13, height: 1.4, color: Palette.of(context).muted)),
          const SizedBox(height: 16),
        ],
      );
}
