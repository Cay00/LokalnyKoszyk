import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/widgets/common/screen_header.dart';

class DiscoverHeader extends StatelessWidget {
  const DiscoverHeader({
    super.key,
    this.locationName = '',
    this.onNotificationsTap,
  });

  final String locationName;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final String place = locationName.trim();
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 50,
        child: Row(
          children: <Widget>[
            ScreenHeaderButton(
              child: SvgPicture.asset(
                'assets/icons/map-pin-area.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Miejsce dostawy',
                    style: AppTypography.caption.copyWith(height: 1.1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.isEmpty ? 'Brak adresu' : place,
                    style: AppTypography.normalBold.copyWith(height: 1.1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ScreenHeaderButton(
              onPressed: onNotificationsTap,
              child: SvgPicture.asset(
                'assets/icons/bell.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
