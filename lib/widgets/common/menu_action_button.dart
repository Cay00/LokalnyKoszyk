import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/themes/app_theme.dart';

class MenuActionButton extends StatelessWidget {
  const MenuActionButton({
    super.key,
    required this.iconAsset,
    required this.label,
    this.onTap,
    this.backgroundColor = AppColors.white,
    this.badgeCount = 0,
    this.badgeSemanticsLabel,
  });

  static const double height = 66;
  static const double _circleSize = 50;
  static const double _circleInset = 8;
  static const double _iconSize = 24;
  static const double _trailingInset = 16;

  final String iconAsset;
  final String label;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final int badgeCount;
  final String? badgeSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppRadius.normal),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.normal),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Row(
            children: <Widget>[
              const SizedBox(width: _circleInset),
              Container(
                width: _circleSize,
                height: _circleSize,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  iconAsset,
                  width: _iconSize,
                  height: _iconSize,
                  colorFilter: const ColorFilter.mode(
                    AppColors.textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: _circleInset),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.normal,
                  ),
                ),
              ),
              if (badgeCount > 0) ...<Widget>[
                Semantics(
                  label: badgeSemanticsLabel ?? '$badgeCount',
                  excludeSemantics: true,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 24),
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accent_2,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              SvgPicture.asset(
                'assets/icons/caret-right.svg',
                width: _iconSize,
                height: _iconSize,
                colorFilter: const ColorFilter.mode(
                  AppColors.textSecondary,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: _trailingInset),
            ],
          ),
        ),
      ),
    );
  }
}
