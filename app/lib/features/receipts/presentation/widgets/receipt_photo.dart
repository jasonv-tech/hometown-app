import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/db/database.dart';

/// Where to read a receipt's photo from.
///
/// This device's own file is preferred: it renders instantly and works with no
/// signal. A phone that never scanned this receipt has no such file — the row
/// arrives from the sync with an empty path — and falls back to the copy in
/// the account. Null means there is no photo to show anywhere.
ImageProvider? receiptPhotoProvider(Receipt receipt) {
  if (receipt.photoPath.isNotEmpty && File(receipt.photoPath).existsSync()) {
    return FileImage(File(receipt.photoPath));
  }
  final url = receipt.photoUrl;
  return url == null || url.isEmpty ? null : NetworkImage(url);
}

/// A receipt's photo, from wherever it lives, or a placeholder when the photo
/// is gone (an old receipt whose file was lost before photos were backed up).
class ReceiptPhoto extends StatelessWidget {
  const ReceiptPhoto({
    required this.receipt,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    super.key,
  });

  final Receipt receipt;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final image = receiptPhotoProvider(receipt);
    if (image == null) return _Missing(width: width, height: height);

    return Image(
      image: image,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, _, _) => _Missing(width: width, height: height),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      constraints: const BoxConstraints(minHeight: 64),
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.receipt_long_outlined, color: scheme.onSurfaceVariant),
    );
  }
}
