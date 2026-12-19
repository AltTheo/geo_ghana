import 'package:material_ui/material_ui.dart';

/// Brand colours taken from the Geo Ghana prototype HTML.
class GG {
  static const red = Color(0xFFB8452B);
  static const gold = Color(0xFFE8B02E);
  static const green = Color(0xFF1F7A4D);
  static const blue = Color(0xFF2F7FD1);
  static const darkInk = Color(0xFF1D1F22);
  static const roadGold = Color(0xFFF2C14E);
  static const roadGoldEdge = Color(0xFFB98530);
}

/// Light / dark surface colours (the CSS variables in the prototype).
class Palette {
  final Color bg, ink, panel, muted, line, map, road, roadEdge, block, park, sea;

  const Palette({
    required this.bg,
    required this.ink,
    required this.panel,
    required this.muted,
    required this.line,
    required this.map,
    required this.road,
    required this.roadEdge,
    required this.block,
    required this.park,
    required this.sea,
  });

  static const light = Palette(
    bg: Color(0xFFE8E3D8),
    ink: Color(0xFF1D1F22),
    panel: Color(0xFFFFFFFF),
    muted: Color(0xFF6B6F75),
    line: Color(0xFFD9D4C8),
    map: Color(0xFFEFEBE1),
    road: Color(0xFFFFFFFF),
    roadEdge: Color(0xFFCFC9BA),
    block: Color(0xFFDDD6C6),
    park: Color(0xFFC6DBB3),
    sea: Color(0xFFB7D2EA),
  );

  static const dark = Palette(
    bg: Color(0xFF15171A),
    ink: Color(0xFFF1EFE9),
    panel: Color(0xFF22252A),
    muted: Color(0xFF9AA0A8),
    line: Color(0xFF33373D),
    map: Color(0xFF2A2D31),
    road: Color(0xFF3B3F45),
    roadEdge: Color(0xFF4A4F56),
    block: Color(0xFF35393E),
    park: Color(0xFF2E4234),
    sea: Color(0xFF1F3A52),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: GG.red,
    brightness: brightness,
  ).copyWith(primary: GG.red, surface: p.panel, onSurface: p.ink);
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.panel,
    dividerColor: p.line,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: GG.green,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35, fontWeight: FontWeight.w600),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? GG.green : p.line,
      ),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}

/// Shows the app's custom snackbar: brand green, rounded, with an icon badge.
void toast(BuildContext context, String message, {IconData icon = Icons.info_outline_rounded}) =>
    toastOn(ScaffoldMessenger.of(context), message, icon: icon);

/// Same as [toast], for when the page that triggered it is closing: grab the
/// messenger before `Navigator.pop`, then show the message on the next page.
void toastOn(ScaffoldMessengerState messenger, String message, {IconData icon = Icons.info_outline_rounded}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2600),
        padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
        content: Row(children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ]),
      ),
    );
}
