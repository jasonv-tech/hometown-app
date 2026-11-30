import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';

/// Centralized snackbars so tone and layout stay consistent. Use [show] for
/// neutral/transient feedback, [success] for completed actions, and
/// `isError: true` for failures. For destructive-undo actions, pass a
/// [SnackBarAction].
abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    SnackBarAction? action,
  }) => _show(
    context,
    message,
    icon: isError ? AppIcons.warning : null,
    iconColor: Colors.white,
    background: isError ? AppColors.danger : null,
    action: action,
  );

  static void success(
    BuildContext context,
    String message, {
    SnackBarAction? action,
  }) => _show(
    context,
    message,
    icon: AppIcons.successFill,
    iconColor: AppColors.success,
    action: action,
  );

  static void _show(
    BuildContext context,
    String message, {
    IconData? icon,
    Color? iconColor,
    Color? background,
    SnackBarAction? action,
  }) {
    final content = icon == null
        ? Text(message)
        : Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: Sp.s10),
              Expanded(child: Text(message)),
            ],
          );

    // A snackbar belongs to the page's Scaffold, which sits *under* a bottom
    // sheet or a dialog. Raised from a form sheet it was drawn behind the
    // sheet: Jason, 11 October, tapped Save on Edit job four times while the
    // reason it was refused showed as a red sliver under the sheet ("I cant
    // reschedule jobs"). Over a modal it goes on the root overlay instead,
    // above everything. An action needs the real snackbar, so it keeps it.
    if (action == null && ModalRoute.of(context) is PopupRoute) {
      _showOverModal(context, content, background);
      return;
    }

    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: content,
        action: action,
        backgroundColor: background,
        duration: _duration,
      ),
    );
  }

  static const _duration = Duration(seconds: 3);

  static OverlayEntry? _overModal;

  static void _showOverModal(
    BuildContext context,
    Widget content,
    Color? background,
  ) {
    _overModal?.remove();
    final theme = Theme.of(context).snackBarTheme;
    late final OverlayEntry entry;
    void dismiss() {
      if (_overModal != entry) return;
      entry.remove();
      _overModal = null;
    }

    entry = OverlayEntry(
      builder: (ctx) {
        final media = MediaQuery.of(ctx);
        return Positioned(
          left: Sp.s16,
          right: Sp.s16,
          bottom:
              Sp.s16 +
              (media.viewInsets.bottom > 0
                  ? media.viewInsets.bottom
                  : media.padding.bottom),
          child: Semantics(
            liveRegion: true,
            child: GestureDetector(
              onTap: dismiss,
              child: Material(
                color: background ?? theme.backgroundColor,
                shape: theme.shape,
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.s16,
                    vertical: Sp.s14,
                  ),
                  child: DefaultTextStyle.merge(
                    style: theme.contentTextStyle,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    _overModal = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
    Future<void>.delayed(_duration, dismiss);
  }
}
