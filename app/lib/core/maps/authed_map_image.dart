import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hometown_workforce/core/network/api_client.dart';

/// Fetches a map image (static/route) from the server proxy THROUGH Dio, so the
/// auth-token interceptor applies. We can't use Image.network with a manual
/// header because the token is injected per-request by the interceptor, not
/// stored in dio.options.headers — so a plain Image.network gets a 302/401 and
/// shows nothing. [refreshKey] forces a refetch (live tracking).
class AuthedMapImage extends ConsumerStatefulWidget {
  const AuthedMapImage({
    required this.path,
    required this.errorBuilder,
    super.key,
    this.refreshKey,
  });

  final String path; // e.g. /api/app/staticmap?...
  final Widget Function(BuildContext) errorBuilder;
  final String? refreshKey;

  @override
  ConsumerState<AuthedMapImage> createState() => _AuthedMapImageState();
}

class _AuthedMapImageState extends ConsumerState<AuthedMapImage> {
  Uint8List? _bytes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(AuthedMapImage old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path || old.refreshKey != widget.refreshKey) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final dio = ref.read(apiClientProvider).dio;
      final res = await dio.get<List<int>>(
        widget.path,
        options: Options(responseType: ResponseType.bytes),
      );
      if (!mounted) return;
      final data = res.data;
      if (data == null || data.isEmpty) {
        setState(() => _failed = true);
        return;
      }
      setState(() {
        _bytes = Uint8List.fromList(data);
        _failed = false;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.errorBuilder(context);
    if (_bytes == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    return Image.memory(
      _bytes!,
      fit: BoxFit.cover,
      width: double.infinity,
      gaplessPlayback: true,
      errorBuilder: (c, _, _) => widget.errorBuilder(c),
    );
  }
}
