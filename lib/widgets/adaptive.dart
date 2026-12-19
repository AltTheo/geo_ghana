import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoTheme,
        CupertinoThemeData,
        showCupertinoDialog,
        showCupertinoModalPopup;
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';

/// Platform-specific dialogs and action sheets.
///
/// iOS and macOS get Apple's native-style alert dialog and action sheet.
/// Android and everything else get the app's Material versions.

bool isApple(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// One button in a dialog or action sheet. Its callback runs after the
/// dialog or sheet has closed.
class SheetAction {
  final String label;
  final VoidCallback? onPressed;
  final bool primary, destructive;
  const SheetAction(this.label, {this.onPressed, this.primary = false, this.destructive = false});
}

CupertinoThemeData _cupertinoTheme(BuildContext context) => CupertinoThemeData(
      brightness: Theme.of(context).brightness,
      primaryColor: GG.red,
    );

/// Action sheet: a Cupertino action sheet on Apple platforms, the app's
/// rounded Material bottom sheet elsewhere.
///
/// [tag] and [extra] (e.g. a status chip or warning box) sit with the
/// message. [cancelLabel] adds a separate cancel button; on Apple platforms
/// one is always shown, as iOS expects.
Future<void> showActionSheet(
  BuildContext context, {
  required String title,
  required String message,
  Widget? tag,
  Widget? extra,
  required List<SheetAction> actions,
  String? cancelLabel,
}) async {
  SheetAction? chosen;

  if (isApple(context)) {
    final p = Palette.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (sheet) => CupertinoTheme(
        data: _cupertinoTheme(context),
        child: CupertinoActionSheet(
          title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          message: Column(mainAxisSize: MainAxisSize.min, children: [
            if (tag != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: tag),
            Text(message, style: TextStyle(fontSize: 13, height: 1.4, color: p.muted)),
            if (extra != null) Padding(padding: const EdgeInsets.only(top: 10), child: extra),
          ]),
          actions: [
            for (final a in actions)
              CupertinoActionSheetAction(
                isDefaultAction: a.primary,
                isDestructiveAction: a.destructive,
                onPressed: () {
                  chosen = a;
                  Navigator.pop(sheet);
                },
                child: Text(a.label),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(sheet),
            child: Text(cancelLabel ?? 'Cancel'),
          ),
        ),
      ),
    );
  } else {
    Widget button(SheetAction a, BuildContext sheet) {
      void press() {
        chosen = a;
        Navigator.pop(sheet);
      }

      return a.primary
          ? GoButton(a.label, onPressed: press, color: a.destructive ? GG.red : GG.green)
          : LineButton(a.label, big: true, onPressed: press);
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Palette.of(context).panel,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheet) {
        // Two short choices and no cancel: show them side by side.
        final sideBySide =
            actions.length == 2 && cancelLabel == null && actions.every((a) => a.label.length <= 16);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (tag != null) Align(alignment: Alignment.centerLeft, child: tag),
              SheetTitle(title),
              SheetBody(message),
              ?extra,
              if (sideBySide)
                Row(children: [
                  Expanded(child: button(actions[0], sheet)),
                  const SizedBox(width: 8),
                  Expanded(child: button(actions[1], sheet)),
                ])
              else ...[
                for (final a in actions)
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: button(a, sheet)),
                if (cancelLabel != null)
                  LineButton(cancelLabel, big: true, onPressed: () => Navigator.pop(sheet)),
              ],
            ]),
          ),
        );
      },
    );
  }

  chosen?.onPressed?.call();
}

/// Alert dialog: a Cupertino alert on Apple platforms, a Material alert
/// elsewhere.
Future<void> showAppDialog(
  BuildContext context, {
  required String title,
  required String message,
  required List<SheetAction> actions,
}) async {
  SheetAction? chosen;

  if (isApple(context)) {
    await showCupertinoDialog<void>(
      context: context,
      builder: (d) => CupertinoTheme(
        data: _cupertinoTheme(context),
        child: CupertinoAlertDialog(
          title: Text(title),
          content: Padding(padding: const EdgeInsets.only(top: 6), child: Text(message)),
          actions: [
            for (final a in actions)
              CupertinoDialogAction(
                isDefaultAction: a.primary,
                isDestructiveAction: a.destructive,
                onPressed: () {
                  chosen = a;
                  Navigator.pop(d);
                },
                child: Text(a.label),
              ),
          ],
        ),
      ),
    );
  } else {
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(message),
        actions: [
          for (final a in actions)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: a.destructive ? GG.red : null),
              onPressed: () {
                chosen = a;
                Navigator.pop(d);
              },
              child: Text(a.label, style: TextStyle(fontWeight: a.primary ? FontWeight.w800 : FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  chosen?.onPressed?.call();
}
