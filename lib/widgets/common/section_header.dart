import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/themes/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.titleCount,
    this.actionLabel,
  });

  final String title;
  /// Liczba w nawiasie obok tytułu, kolorem [AppColors.textSecondary] (null = ukryj).
  final int? titleCount;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  title,
                  style: AppTypography.header,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (titleCount != null)
                Text(
                  ' ($titleCount)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          Flexible(
            child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Flexible(
                child: Text(
                  actionLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ),
              const SizedBox(width: 4),
              SvgPicture.asset(
                'assets/icons/caret-right.svg',
                width: 12,
                height: 12,
                colorFilter: const ColorFilter.mode(
                  AppColors.accent,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
          ),
      ],
    );
  }
}
