import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// A compact, tappable chip showing a linked customer or job (icon + name).
/// Surfaces the customerId / jobId that records already store but that the UI
/// never showed, and deep-links to that entity's detail page.
class LinkedEntityChip extends StatelessWidget {
  const LinkedEntityChip.customer({
    required this.name,
    required this.id,
    super.key,
  })  : _icon = AppIcons.user,
        _route = '/customer/';

  const LinkedEntityChip.job({
    required this.name,
    required this.id,
    super.key,
  })  : _icon = AppIcons.job,
        _route = '/job/';

  final String name;
  final int id;
  final IconData _icon;
  final String _route;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => unawaited(context.push('$_route$id')),
      borderRadius: BorderRadius.circular(Rd.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Sp.s10, vertical: Sp.s4),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Rd.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 13, color: context.portal.accent),
            const SizedBox(width: Sp.s6),
            Flexible(child: BodyText.s(name, maxLines: 1)),
          ],
        ),
      ),
    );
  }
}
