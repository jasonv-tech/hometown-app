import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/photo_viewer.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';

/// A job photo is either already hosted or still a file waiting to upload, and
/// every screen that shows one has to handle both — that choice lives here so
/// no caller has to remember it.
ImageProvider jobPhotoProvider(String path) =>
    isHostedPhoto(path) ? NetworkImage(path) : FileImage(File(path));

/// Square thumbnail for a job photo, hosted or local.
class JobPhotoThumb extends StatelessWidget {
  const JobPhotoThumb({
    required this.path,
    this.size = 84,
    this.onTap,
    super.key,
  });

  final String path;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Rd.medium),
        child: Image(
          image: jobPhotoProvider(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          // A hosted photo that's still downloading shouldn't collapse the row.
          frameBuilder: (context, child, frame, wasSync) => wasSync || frame != null
              ? child
              : _Placeholder(size: size),
          errorBuilder: (context, _, _) => _Placeholder(size: size, failed: true),
        ),
      ),
    );
  }
}

/// Add/remove strip for a job's photos, shared by the job editor and the
/// in-chat job sheet so both behave the same.
class JobPhotoPicker extends StatelessWidget {
  const JobPhotoPicker({
    required this.paths,
    required this.onAdd,
    required this.onRemove,
    this.label = true,
    super.key,
  });

  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final bool label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label) ...[
          LabelText.s(context.l10n.jobPhotos, uppercase: true),
          const SizedBox(height: Sp.s6),
        ],
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < paths.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: Sp.s8),
                  child: Stack(
                    children: [
                      JobPhotoThumb(
                        path: paths[i],
                        onTap: () => PhotoViewer.show(
                          context,
                          [for (final p in paths) jobPhotoProvider(p)],
                          initialIndex: i,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => onRemove(i),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(Rd.medium),
                    border: Border.all(
                      color: context.colors.outline.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(AppIcons.camera, color: context.portal.accent),
                      const SizedBox(height: Sp.s2),
                      LabelText.s(context.l10n.jobAddPhotos),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, this.failed = false});

  final double size;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      child: Icon(
        failed ? Icons.broken_image_outlined : Icons.image_outlined,
        size: size * 0.35,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
