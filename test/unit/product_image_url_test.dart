import 'package:flutter_test/flutter_test.dart';
import 'package:lokalny_koszyk/core/media/product_image_url.dart';
import 'package:lokalny_koszyk/core/supabase/supabase_config.dart';

void main() {
  test('resolves storage, network and asset paths', () {
    expect(resolveProductImageUrl(null), isNull);
    expect(resolveProductImageUrl('  '), isNull);
    expect(resolveProductImageUrl('assets/images/food_default.png'), isNull);
    expect(
      resolveProductImageUrl('https://images.unsplash.com/photo-1?w=10'),
      'https://images.unsplash.com/photo-1?w=10',
    );
    expect(
      resolveProductImageUrl('seller-1/product 2/a.jpg'),
      '${SupabaseConfig.projectUrl}/storage/v1/object/public/product-images/seller-1/product%202/a.jpg',
    );
  });

  test('classifies image sources', () {
    expect(productImageSource(''), ProductImageSource.none);
    expect(productImageSource('assets/x.png'), ProductImageSource.asset);
    expect(productImageSource('https://x/y.jpg'), ProductImageSource.network);
    expect(productImageSource('a/b/c.jpg'), ProductImageSource.network);
    expect(isStorageImagePath('a/b/c.jpg'), isTrue);
    expect(isStorageImagePath('https://x/y.jpg'), isFalse);
    expect(isStorageImagePath('assets/x.png'), isFalse);
  });

  test('picks main image, then lowest position', () {
    expect(pickMainImagePath(null), isNull);
    expect(pickMainImagePath(<dynamic>[]), isNull);
    expect(
      pickMainImagePath(<dynamic>[
        <String, dynamic>{'path': 'b', 'is_main': false, 'position': 0},
        <String, dynamic>{'path': 'a', 'is_main': true, 'position': 2},
      ]),
      'a',
    );
    expect(
      pickMainImagePath(<dynamic>[
        <String, dynamic>{'path': 'c', 'is_main': false, 'position': 2},
        <String, dynamic>{'path': 'b', 'is_main': false, 'position': 1},
      ]),
      'b',
    );
  });
}
