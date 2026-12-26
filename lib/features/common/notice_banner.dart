import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A short message above the video list, with an optional [action] beside it.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: colors.amber, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 14, height: 1.35),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
