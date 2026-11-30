import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:video_player/video_player.dart';

/// One video attached to a feed post.
class PostVideo {
  const PostVideo({
    required this.url,
    this.thumbnail,
    this.processing = false,
    this.failed = false,
    this.durationSeconds,
  });

  factory PostVideo.fromJson(Map<String, dynamic> j) => PostVideo(
        url: (j['url'] ?? '').toString(),
        thumbnail: j['thumbnail'] as String?,
        processing: j['processing'] == true,
        failed: j['failed'] == true,
        durationSeconds: (j['duration'] as num?)?.toInt(),
      );

  final String url;
  final String? thumbnail;

  /// Still transcoding on the server. The public never sees this state (the
  /// feed hides processing-only posts); the author does, so we show "Encoding…".
  final bool processing;

  /// Server transcode failed — show a clear failed state instead of an
  /// eternal "Encoding…" spinner.
  final bool failed;
  final int? durationSeconds;
}

/// Full-bleed feed video. Shows the poster + a play button; on tap it loads and
/// plays (muted, looping) with a tap-to-mute toggle. While the server is still
/// transcoding it shows an "Encoding…" overlay instead of a broken player.
class FeedVideo extends StatefulWidget {
  const FeedVideo({required this.video, required this.height, super.key});

  final PostVideo video;
  final double height;

  @override
  State<FeedVideo> createState() => _FeedVideoState();
}

class _FeedVideoState extends State<FeedVideo> {
  VideoPlayerController? _controller;
  bool _initializing = false;
  bool _muted = true;

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  Future<void> _play() async {
    if (widget.video.processing || _initializing || _controller != null) return;
    setState(() => _initializing = true);
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.video.url));
    try {
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(0);
      await c.play();
      if (!mounted) {
        unawaited(c.dispose());
        return;
      }
      setState(() {
        _controller = c;
        _initializing = false;
      });
    } on Object {
      unawaited(c.dispose());
      if (mounted) setState(() => _initializing = false);
    }
  }

  void _toggleMute() {
    final c = _controller;
    if (c == null) return;
    setState(() => _muted = !_muted);
    unawaited(c.setVolume(_muted ? 0 : 1));
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.video;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_controller != null && _controller!.value.isInitialized)
              GestureDetector(
                onTap: _toggleMute,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                ),
              )
            else ...[
              // Poster (thumbnail) under the controls.
              if (v.thumbnail != null && v.thumbnail!.isNotEmpty)
                Image.network(v.thumbnail!, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink()),
              if (v.failed)
                _VideoStatusOverlay(
                  icon: Icons.error_outline_rounded,
                  label: context.l10n.feedVideoFailed,
                )
              else if (v.processing)
                _EncodingOverlay()
              else
                Center(
                  child: _initializing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : GestureDetector(
                          onTap: () => unawaited(_play()),
                          child: Container(
                            padding: const EdgeInsets.all(Sp.s14),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.play_arrow_rounded,
                                size: 40, color: Colors.white),
                          ),
                        ),
                ),
            ],
            // Mute indicator while playing.
            if (_controller != null)
              Positioned(
                right: Sp.s10,
                bottom: Sp.s10,
                child: Container(
                  padding: const EdgeInsets.all(Sp.s6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown to the author while their video is still transcoding server-side.
class _EncodingOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: Sp.s10),
            LabelText.s(context.l10n.feedVideoEncoding, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

/// A static status overlay (icon + label) — e.g. a failed transcode.
class _VideoStatusOverlay extends StatelessWidget {
  const _VideoStatusOverlay({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.45),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: Sp.s10),
            LabelText.s(label, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
