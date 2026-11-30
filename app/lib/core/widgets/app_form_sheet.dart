import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// How an [AppFormSheet] is presented. Picked from the screen, not the caller.
enum FormSheetVariant {
  /// Bottom sheet. Phone held upright: comes from the thumb, covers the screen.
  sheet,

  /// Centred dialog. Tablets and other roomy screens.
  dialog,

  /// A full page with its own app bar. Short screens — a phone turned
  /// sideways — where the keyboard leaves no room for anything smaller.
  fullScreen,
}

/// A modal form container (new job, new customer, refer, change password).
/// Handles the title, keyboard inset and scrolling so callers only supply the
/// fields. Open it with [AppFormSheet.show].
///
/// The presentation changes with the screen because one shape cannot fit all
/// three. A bottom sheet is sized by whatever the keyboard leaves above it,
/// which is most of a phone screen and almost none of a sideways one; on a
/// 1280x800 tablet Material also caps it at 640dp wide, so "New job" opened
/// as a narrow box adrift in the middle of the screen with two thirds of it
/// left grey. Jason reported exactly that.
class AppFormSheet extends StatelessWidget {
  const AppFormSheet({
    required this.title,
    required this.child,
    this.variant = FormSheetVariant.sheet,
    super.key,
  });

  final String title;
  final Widget child;
  final FormSheetVariant variant;

  /// The width at which this app already decides a screen is "big": the same
  /// number `BottomNavShell` uses to swap the bottom bar for a side rail. A
  /// screen wide enough to give up its bottom bar is wide enough that a
  /// bottom sheet is the wrong shape for a form, and sharing the number means
  /// the two decisions can never disagree about what a tablet is.
  ///
  /// Deliberately not 700. Jason's device measures about 710dp, and a
  /// threshold three per cent below the one device we know is affected is not
  /// a threshold, it is a coincidence.
  static const double wideBreakpoint = 600;

  /// Below this there is no room for a floating box once the keyboard opens.
  static const double shortBreakpoint = 500;

  /// Material's own guidance: a full-screen dialog once the screen is too
  /// short for a floating one, a centred dialog once it is wide enough that a
  /// full-width sheet would stretch a form across the whole display.
  ///
  /// Height is checked first and against the *whole* screen rather than what
  /// is left above the keyboard, so the choice does not flip the moment the
  /// user starts typing.
  static FormSheetVariant variantFor(Size size) {
    if (size.height < shortBreakpoint) return FormSheetVariant.fullScreen;
    if (size.width >= wideBreakpoint) return FormSheetVariant.dialog;

    return FormSheetVariant.sheet;
  }

  /// Presents the form and returns whatever it pops with (e.g. `true` on save,
  /// `null` on dismiss).
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    // Use the warm app canvas (not pure-white surface0) so the white/tinted
    // fields sitting on top keep the same depth they have on every screen —
    // a pure-white sheet flattens the whole form and reads cold.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.canvasDark : AppColors.canvasLight;

    switch (variantFor(MediaQuery.sizeOf(context))) {
      case FormSheetVariant.fullScreen:
        return Navigator.of(context).push<T>(
          MaterialPageRoute<T>(
            fullscreenDialog: true,
            builder: (_) => Scaffold(
              backgroundColor: background,
              appBar: AppBar(
                backgroundColor: background,
                title: TitleText.m(title),
                elevation: 0,
              ),
              body: SafeArea(
                child: AppFormSheet(
                  title: title,
                  variant: FormSheetVariant.fullScreen,
                  child: child,
                ),
              ),
            ),
          ),
        );

      case FormSheetVariant.dialog:
        return showDialog<T>(
          context: context,
          builder: (ctx) {
            final media = MediaQuery.of(ctx);
            // Never ask for more height than there is. An earlier version
            // floored this at 320dp so a short form would not render as a
            // sliver, which overflowed by 138px the moment a sideways phone
            // opened its keyboard — the fullScreen variant is the answer to
            // that case, not a minimum height here.
            final maxHeight =
                (media.size.height - media.viewInsets.bottom - Sp.s48).clamp(
                  0.0,
                  media.size.height * 0.9,
                );

            return Dialog(
              backgroundColor: background,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: Sp.s24,
                vertical: Sp.s24,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(Rd.xl)),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 560,
                  maxHeight: maxHeight,
                ),
                child: AppFormSheet(
                  title: title,
                  variant: FormSheetVariant.dialog,
                  child: child,
                ),
              ),
            );
          },
        );

      case FormSheetVariant.sheet:
        return showModalBottomSheet<T>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: background,
          // The theme turns Material's own drag handle on globally, and this
          // widget draws one too, so every form sheet in the app has been
          // showing two stacked handles. Visible in Jason's screenshot. Ours
          // is the one that stays, because the dialog and full-screen variants
          // never get Material's.
          showDragHandle: false,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xl)),
          ),
          builder: (_) => AppFormSheet(title: title, child: child),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSheet = variant == FormSheetVariant.sheet;

    // The app draws edge-to-edge, so a bottom sheet reaches the physical
    // bottom and the navigation bar sits on top of whatever ends there. The
    // dialog is inset from every edge and the full-screen page has a SafeArea,
    // so neither has that gap to fill.
    final safeBottom = isSheet ? MediaQuery.paddingOf(context).bottom : 0.0;

    final content = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Sp.s20,
        Sp.s12,
        Sp.s20,
        Sp.s24 + safeBottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isSheet) ...[
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: Sp.s16),
                decoration: BoxDecoration(
                  color: context.colors.outlineVariant,
                  borderRadius: BorderRadius.circular(Rd.pill),
                ),
              ),
            ),
          ],
          // The full-screen variant already shows the title in its app bar.
          if (variant != FormSheetVariant.fullScreen) ...[
            TitleText.m(title),
            const SizedBox(height: Sp.s16),
          ],
          child,
        ],
      ),
    );

    // Only the bottom sheet has to lift itself clear of the keyboard: the
    // dialog is moved by its own inset padding and bounded by maxHeight, and
    // the full-screen page is resized by the Scaffold.
    if (!isSheet) return content;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: content,
    );
  }
}
