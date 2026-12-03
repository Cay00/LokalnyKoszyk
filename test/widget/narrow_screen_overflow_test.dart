import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/presentation/models/product_ui_model.dart';
import 'package:lokalny_koszyk/screens/product/product_tile.dart';
import 'package:lokalny_koszyk/screens/producer/producer_tile.dart';
import 'package:lokalny_koszyk/screens/profile/order_history/order_history_tile.dart';
import 'package:lokalny_koszyk/widgets/app_bottom_navigation_bar.dart';
import 'package:lokalny_koszyk/widgets/common/menu_action_button.dart';
import 'package:lokalny_koszyk/widgets/common/screen_header.dart';
import 'package:lokalny_koszyk/widgets/common/section_header.dart';
import 'package:lokalny_koszyk/widgets/common/segmented_toggle.dart';
import 'package:lokalny_koszyk/widgets/discover/discover_header.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_tile.dart';
import 'package:lokalny_koszyk/widgets/stats/stats_grid.dart';

const ProductUiModel _longProduct = ProductUiModel(
  id: 'p-long',
  name: 'Bardzo długa nazwa produktu z ekologicznego gospodarstwa rodzinnego',
  producer: 'Gospodarstwo Ekologiczne Zielona Dolina pod Wrocławiem',
  price: '1234,99',
  unit: '/kg',
  distance: '12 km',
  rating: '4,8',
  reviews: '120',
  bgColor: AppColors.background,
  oldPrice: '1500,00',
  unitKey: '/kg',
  packageQuantity: 2.5,
);

Widget _harness(Widget child, {double scale = 1.3}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(320, 640),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

Future<void> _expectNoOverflow(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(320, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  for (final double scale in <double>[1.0, 1.3]) {
    await tester.pumpWidget(_harness(child, scale: scale));
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'overflow at scale $scale');
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('cart product tile with quantity controls fits', (
    WidgetTester tester,
  ) async {
    await _expectNoOverflow(
      tester,
      ProductTile(
        product: _longProduct,
        quantity: 12,
        onOpenDetails: () {},
        onAddToCart: () {},
        onIncreaseQuantity: () {},
        onDecreaseQuantity: () {},
      ),
    );
  });

  testWidgets('screen header with two actions and long title fits', (
    WidgetTester tester,
  ) async {
    await _expectNoOverflow(
      tester,
      ScreenHeader(
        title: 'Zamówienie LK-2026-000123 bardzo długi tytuł',
        leading: const SizedBox(width: 50),
        actions: <Widget>[
          ScreenHeaderButton(onPressed: () {}, child: const Icon(Icons.share)),
          const SizedBox(width: 8),
          ScreenHeaderButton(
            onPressed: () {},
            child: const Icon(Icons.favorite),
          ),
        ],
      ),
    );
  });

  testWidgets('discover header with long address fits', (
    WidgetTester tester,
  ) async {
    await _expectNoOverflow(
      tester,
      const DiscoverHeader(
        locationName: 'ul. Bardzo Długa Nazwa Ulicy 123/45, 50-001 Wrocław',
      ),
    );
  });

  testWidgets('bottom navigation bar fits at common text scales', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final double scale in <double>[0.85, 1.0, 1.1, 1.15, 1.3]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(320, 640),
              textScaler: TextScaler.linear(scale),
              viewPadding: const EdgeInsets.only(bottom: 24),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: AppBottomNavigationBar(currentIndex: 1, onTap: (_) {}),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'overflow at $scale');
    }
  });

  testWidgets('home header has no search button', (WidgetTester tester) async {
    await tester.pumpWidget(
      _harness(const DiscoverHeader(locationName: 'Wrocław')),
    );
    expect(find.text('Wrocław'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ScreenHeaderButton), findsNWidgets(2));
  });

  testWidgets('three-option segmented toggle fits', (
    WidgetTester tester,
  ) async {
    await _expectNoOverflow(
      tester,
      SegmentedToggle<int>(
        value: 0,
        onChanged: (_) {},
        options: const <SegmentedToggleOption<int>>[
          SegmentedToggleOption<int>(
            value: 0,
            label: 'Adres',
            iconAsset: 'assets/icons/map-pin-area.svg',
          ),
          SegmentedToggleOption<int>(
            value: 1,
            label: 'Kontakt',
            iconAsset: 'assets/icons/chat-circle-dots.svg',
          ),
          SegmentedToggleOption<int>(
            value: 2,
            label: 'Płatność',
            iconAsset: 'assets/icons/hand-coins.svg',
          ),
        ],
      ),
    );
  });

  final Map<String, Widget> tiles = <String, Widget>{
    'section header': const SectionHeader(
      title: 'Wszystkie produkty od tego sprzedawcy w okolicy',
      titleCount: 128,
      actionLabel: 'Zobacz więcej',
    ),
    'order history tile': const OrderHistoryTile(
      orderNumber: 'LK-2026-000123456',
      status: 'Gotowe do odbioru',
      date: '18.11.2026',
      total: '12 345,67 PLN',
    ),
    'menu action button': const MenuActionButton(
      iconAsset: 'assets/icons/star.svg',
      label: 'Opinie o moich produktach i odpowiedzi kupujących',
    ),
    'producer tile': const ProducerTile(
      name: 'Gospodarstwo Ekologiczne Zielona Dolina',
      distance: '12 km',
      rating: '4,8',
      reviews: '1234',
      verified: true,
    ),
    'review tile': ReviewTile(
      review: Review(
        id: 'r1',
        productId: 'p1',
        productName: 'Ser koryciński dojrzewający z ziołami',
        rating: 4,
        comment: 'Świetny ser, polecam każdemu kto lubi wyraziste smaki.',
        createdAt: DateTime(2026, 11, 18),
        authorName: 'Krzysztof',
      ),
      showProductName: true,
      trailing: IconButton(
        onPressed: () {},
        icon: const Icon(Icons.delete_outline),
      ),
    ),
    'rating summary': const RatingSummaryBadge(
      summary: RatingSummary(average: 4.25, count: 122),
    ),
    'stats grid': const StatsGrid(
      items: <StatItem>[
        StatItem(label: 'Przychód (zrealizowane)', value: '123 456,78 zł'),
        StatItem(label: 'Sprzedane sztuki / jedn.', value: '1234,50'),
        StatItem(label: 'Opinie (30 dni)', value: '12'),
      ],
    ),
  };

  for (final MapEntry<String, Widget> entry in tiles.entries) {
    testWidgets('${entry.key} fits', (WidgetTester tester) async {
      await _expectNoOverflow(tester, entry.value);
    });
  }

  test('rating summary labels use Polish plural forms', () {
    expect(const RatingSummary(average: 5, count: 1).countLabel, '1 opinia');
    expect(const RatingSummary(average: 5, count: 3).countLabel, '3 opinie');
    expect(const RatingSummary(average: 5, count: 5).countLabel, '5 opinii');
    expect(const RatingSummary(average: 5, count: 12).countLabel, '12 opinii');
    expect(const RatingSummary(average: 5, count: 22).countLabel, '22 opinie');
    expect(const RatingSummary(average: 4.25, count: 2).averageLabel, '4,3');
    expect(RatingSummary.empty.averageLabel, '—');
  });

  test('summarizeReviews averages ratings', () {
    final summary = summarizeReviews(<Review>[
      const Review(
        id: '1',
        productId: 'p',
        productName: 'A',
        rating: 5,
        comment: '',
        createdAt: null,
      ),
      const Review(
        id: '2',
        productId: 'p',
        productName: 'A',
        rating: 2,
        comment: '',
        createdAt: null,
      ),
    ]);
    expect(summary.count, 2);
    expect(summary.average, 3.5);
  });
}
