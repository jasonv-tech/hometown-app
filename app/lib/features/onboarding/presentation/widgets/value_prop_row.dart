import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';

/// One value-proposition line on the onboarding splash: tinted icon + text.
class ValuePropRow extends StatelessWidget {
  const ValuePropRow({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final portal = context.portal;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: portal.accentSoft,
            borderRadius: BorderRadius.circular(Rd.medium),
          ),
          child: Icon(icon, size: 18, color: portal.accentStrong),
        ),
        const SizedBox(width: Sp.s12),
        Expanded(child: BodyText.m(text)),
      ],
    );
  }
}
