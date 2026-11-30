import 'package:flutter/material.dart';

/// Full-screen photo viewer with pinch-to-zoom and swipe between photos.
/// Works for both network and local-file images.
class PhotoViewer extends StatelessWidget {
  const PhotoViewer({
    required this.images,
    this.initialIndex = 0,
    super.key,
  });

  /// Image providers to page through.
  final List<ImageProvider> images;
  final int initialIndex;

  static Future<void> show(
    BuildContext context,
    List<ImageProvider> images, {
    int initialIndex = 0,
  }) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) =>
            PhotoViewer(images: images, initialIndex: initialIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: images.length,
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: Image(
              image: images[i],
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
