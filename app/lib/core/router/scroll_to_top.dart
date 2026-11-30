import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Scroll-to-top signal for the bottom-nav shell (docs/11): re-tapping the
/// active tab scrolls its page back to the top.
///
/// Each shell root owns its OWN [ScrollController] (sharing one across the
/// simultaneously-mounted IndexedStack branches throws "attached to multiple
/// positions" and blanks the page). The shell broadcasts the re-tapped branch
/// index here; the active page reacts via [ScrollToTopMixin]. Inactive pages
/// ignore it, so it's safe even though every branch is mounted at once.
class ScrollToTopSignal extends Notifier<({int branch, int tick})> {
  @override
  ({int branch, int tick}) build() => (branch: -1, tick: 0);

  void request(int branch) => state = (branch: branch, tick: state.tick + 1);
}

final scrollToTopProvider =
    NotifierProvider<ScrollToTopSignal, ({int branch, int tick})>(
      ScrollToTopSignal.new,
    );

/// Mix into a shell-root page's [ConsumerState]. Provide [scrollToTopBranch]
/// (this page's bottom-nav index) and [scrollController] (the page's own
/// controller); the mixin animates it to the top when that branch is
/// re-tapped. Call [listenScrollToTop] once from `build`.
mixin ScrollToTopMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int get scrollToTopBranch;
  ScrollController get scrollController;

  void listenScrollToTop() {
    ref.listen<({int branch, int tick})>(scrollToTopProvider, (_, next) {
      if (next.branch != scrollToTopBranch) return;
      if (!scrollController.hasClients) return;
      unawaited(
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }
}
