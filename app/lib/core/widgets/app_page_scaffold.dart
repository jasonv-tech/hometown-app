import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/services/connectivity_service.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/connection_banner.dart';

/// The standard page scaffold. Provides a title + optional eyebrow/actions
/// app bar, an automatic offline banner, and a safe-area body. Reach for this
/// instead of a raw Scaffold in feature pages.
class AppPageScaffold extends ConsumerWidget {
  const AppPageScaffold({
    required this.body,
    super.key,
    this.title,
    this.eyebrow,
    this.actions,
    this.leading,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.fromLTRB(Sp.s16, Sp.s16, Sp.s16, Sp.s24),
    this.scrollable = true,
    this.scrollController,
  });

  final Widget body;
  final String? title;
  final String? eyebrow;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final bool scrollable;

  /// Optional controller for the scroll body. Shell-root pages pass their own
  /// (one per page — never a shared one, which collides across the mounted
  /// IndexedStack branches) to drive scroll-to-top on tab re-tap.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider);

    // On wide screens (tablet / iPad) cap the content to a single centered
    // column so the UI doesn't stretch edge-to-edge and read as a blown-up
    // phone app. On phones the screen is narrower than the cap, so this is a
    // no-op. Applied here so EVERY page using this scaffold adapts at once.
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
        // A floating button never sits on the last row it can scroll past
        // (it covered "Delete job").
        child: Padding(
          padding: scrollable && floatingActionButton != null
              ? padding.add(const EdgeInsets.only(bottom: Sp.s48 + Sp.s40))
              : padding,
          child: body,
        ),
      ),
    );
    final scrollBody = scrollable
        ? SingleChildScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: content,
          )
        : content;

    return Scaffold(
      appBar: title != null
          ? AppBar(
              leading: leading,
              titleSpacing: leading == null ? Sp.s16 : 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (eyebrow != null)
                    LabelText.s(
                      eyebrow!,
                      uppercase: true,
                      color: context.portal.accent,
                    ),
                  TitleText.l(title!),
                ],
              ),
              actions: actions,
            )
          : null,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Column(
        children: [
          if (!online) const ConnectionBanner(),
          Expanded(
            child: SafeArea(top: title == null, child: scrollBody),
          ),
        ],
      ),
    );
  }
}
