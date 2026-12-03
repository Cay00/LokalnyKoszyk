import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lokalny_koszyk/screens/profile/seller/product_images_editor.dart';
import 'package:lokalny_koszyk/widgets/common/product_photo.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(320, 640),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows add tile until the limit is reached', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(
        ProductImagesEditor(
          images: const <ProductImageDraft>[
            ProductImageDraft.saved('assets/images/food_default.png'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
    expect(find.text('Główne'), findsOneWidget);
    expect(find.text('Zdjęcia (1/3)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrap(
        ProductImagesEditor(
          images: const <ProductImageDraft>[
            ProductImageDraft.saved('assets/images/food_default.png'),
            ProductImageDraft.saved('assets/images/food_default.png'),
            ProductImageDraft.saved('assets/images/food_default.png'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
    expect(find.byType(ProductPhoto), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('moves tapped image to the front as main', (
    WidgetTester tester,
  ) async {
    List<ProductImageDraft>? changed;
    await tester.pumpWidget(
      _wrap(
        ProductImagesEditor(
          images: const <ProductImageDraft>[
            ProductImageDraft.saved('assets/a.png'),
            ProductImageDraft.saved('assets/b.png'),
          ],
          onChanged: (List<ProductImageDraft> next) => changed = next,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Zdjęcie 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ustaw jako główne'));
    await tester.pumpAndSettle();
    expect(changed!.map((ProductImageDraft d) => d.path), <String>[
      'assets/b.png',
      'assets/a.png',
    ]);
  });

  testWidgets('product photo falls back to default asset without a path', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProductPhoto()));
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, ProductPhoto.defaultFallbackAsset);
  });
}
