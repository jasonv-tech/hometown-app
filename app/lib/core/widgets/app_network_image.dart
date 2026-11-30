import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Network image with on-disk caching. Use instead of [Image.network] in lists
/// and feeds so images aren't re-downloaded on every rebuild/scroll. Falls back
/// to a neutral box on error and a subtle placeholder while loading.
class AppNetworkImage extends StatefulWidget {
  const AppNetworkImage({
    required this.url,
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorWidget,
    this.retryOnError = true,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? errorWidget;

  /// Try once more, shortly, before showing the broken box.
  ///
  /// A freshly posted photo is refused for the few seconds its post spends in
  /// moderation, and the cache remembered that refusal: the owner reported
  /// "some of the before and after pics are still not loading, 1 out of every
  /// 10 or 15". Matching the timestamps, each failure landed in the same minute
  /// the post was published — the app asked while the check was still running,
  /// got a 403, and kept showing grey long after the photo was approved.
  final bool retryOnError;

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  /// Bumped to force a fresh request after a failure.
  int _attempt = 0;
  bool _retryScheduled = false;

  @override
  void didUpdateWidget(AppNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _attempt = 0;
      _retryScheduled = false;
    }
  }

  void _scheduleRetry() {
    if (!widget.retryOnError || _retryScheduled || _attempt > 0) return;
    _retryScheduled = true;

    // Long enough to outlast moderation, which finishes in eight to fifteen
    // seconds, and cheap enough to be wrong about: one extra request.
    Future.delayed(const Duration(seconds: 20), () async {
      if (!mounted) return;
      await CachedNetworkImage.evictFromCache(widget.url);
      if (mounted) setState(() => _attempt++);
    });
  }

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      key: ValueKey('${widget.url}#$_attempt'),
      imageUrl: widget.url,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (context, _) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      errorWidget: (context, _, _) {
        _scheduleRetry();
        return widget.errorWidget ??
            ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.broken_image_outlined,
                color: Theme.of(context).colorScheme.outline,
              ),
            );
      },
    );
  }
}
