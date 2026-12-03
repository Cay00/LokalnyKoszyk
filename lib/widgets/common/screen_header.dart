import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/themes/app_theme.dart';

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions = const <Widget>[],
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final int actionButtons = actions.whereType<ScreenHeaderButton>().length;
    final int sideSlots = actionButtons > 1 ? actionButtons : 1;
    final double titleInset = sideSlots * 58.0;
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: leading ?? const SizedBox(width: 50),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: titleInset),
              child: Center(
                child: Text(
                  title,
                  style: AppTypography.header,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScreenHeaderButton extends StatelessWidget {
  const ScreenHeaderButton({
    super.key,
    required this.child,
    this.onPressed,
    this.splash = true,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool splash;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(25),
        splashFactory: splash ? null : NoSplash.splashFactory,
        overlayColor: splash
            ? null
            : const WidgetStatePropertyAll<Color>(Colors.transparent),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class ScreenHeaderBackButton extends StatelessWidget {
  const ScreenHeaderBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ScreenHeaderButton(
      onPressed: onPressed,
      child: SvgPicture.asset(
        'assets/icons/caret-left.svg',
        width: 24,
        height: 24,
        colorFilter: const ColorFilter.mode(
          AppColors.textPrimary,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
