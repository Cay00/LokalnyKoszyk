import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/media/product_image_url.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    this.path,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.fallbackAsset = defaultFallbackAsset,
  });

  static const String defaultFallbackAsset = 'assets/images/food_default.png';

  final String? path;
  final BoxFit fit;
  final int? cacheWidth;
  final String fallbackAsset;

  Widget _fallback() {
    return Image.asset(
      fallbackAsset,
      fit: fit,
      alignment: Alignment.center,
      errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.background),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (productImageSource(path)) {
      case ProductImageSource.none:
        return _fallback();
      case ProductImageSource.asset:
        return Image.asset(
          path!.trim(),
          fit: fit,
          alignment: Alignment.center,
          errorBuilder: (_, _, _) => _fallback(),
        );
      case ProductImageSource.network:
        final url = resolveProductImageUrl(path)!;
        return Image.network(
          url,
          fit: fit,
          alignment: Alignment.center,
          cacheWidth: cacheWidth,
          loadingBuilder:
              (BuildContext context, Widget child, ImageChunkEvent? progress) {
                if (progress == null) return child;
                return const ColoredBox(
                  color: AppColors.background,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              },
          errorBuilder: (_, _, _) => _fallback(),
        );
    }
  }
}
