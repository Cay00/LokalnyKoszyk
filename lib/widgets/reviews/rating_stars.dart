import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.onChanged,
  });

  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (int i) {
        final star = i + 1;
        final filled = star <= rating;
        final icon = Padding(
          padding: EdgeInsets.symmetric(horizontal: onChanged == null ? 1 : 4),
          child: SvgPicture.asset(
            filled ? 'assets/icons/star-fill.svg' : 'assets/icons/star.svg',
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(
              filled ? AppColors.accent_2 : AppColors.textTertiary,
              BlendMode.srcIn,
            ),
          ),
        );
        if (onChanged == null) return icon;
        return Semantics(
          button: true,
          label: 'Ocena $star z 5',
          child: InkWell(
            onTap: () => onChanged!(star),
            borderRadius: BorderRadius.circular(size),
            child: icon,
          ),
        );
      }),
    );
  }
}
