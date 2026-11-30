import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_network_image.dart';

/// A circular avatar. Shows [imageUrl] when given (with an initials fallback
/// on error/while loading), else initials derived from [label]. Used for
/// users, customers, pros.
class AvatarTile extends StatelessWidget {
  const AvatarTile({
    required this.label,
    super.key,
    this.imageUrl,
    this.size = 36,
    this.background,
    this.foreground,
  });

  /// Source text for initials (e.g. a full name).
  final String label;

  /// Optional remote photo; falls back to initials if null/empty or on error.
  final String? imageUrl;
  final double size;
  final Color? background;
  final Color? foreground;

  String get _initials {
    final parts = label.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  Widget _initialsCircle(BuildContext context) {
    final portal = context.portal;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? portal.accentSoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: context.textStyles.labelLarge?.copyWith(
          fontSize: size * 0.36,
          color: foreground ?? portal.accentStrong,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _initialsCircle(context);
    return ClipOval(
      child: AppNetworkImage(
        url: url,
        width: size,
        height: size,
        errorWidget: _initialsCircle(context),
      ),
    );
  }
}
