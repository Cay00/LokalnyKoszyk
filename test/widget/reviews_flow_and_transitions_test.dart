import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';
import 'package:lokalny_koszyk/screens/producer/producer_tile.dart';
import 'package:lokalny_koszyk/screens/profile/my_reviews_screen.dart';

class _FakeReviewsRepository implements ReviewsRepository {
  final List<Review> reviews = <Review>[];
  final List<ProductToReview> toReview = <ProductToReview>[
    const ProductToReview(
      productId: 'p1',
      productName: 'Pomidory malinowe',
      orderId: 'o1',
      orderNumber: 'ORD-1',
    ),
  ];
  final List<String> submitted = <String>[];

  @override
  Future<List<Review>> getMyReviews() async => List<Review>.of(reviews);

  @override
  Future<List<ProductToReview>> getProductsToReview() async =>
      List<ProductToReview>.of(toReview);

  @override
  Future<void> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    submitted.add('$productId/$orderId/$rating');
    toReview.removeWhere((ProductToReview p) => p.productId == productId);
    reviews.add(
      Review(
        id: 'r-$productId',
        productId: productId,
        productName: 'Pomidory malinowe',
        rating: rating,
        comment: comment ?? '',
        createdAt: DateTime(2026, 11, 19),
        orderId: orderId,
        isMine: true,
      ),
    );
  }

  @override
  Future<void> deleteMyReview(String reviewId) async {}

  @override
  Future<List<Review>> getProductReviews(String productId, {int limit = 50}) async =>
      const <Review>[];

  @override
  Future<List<Review>> getSellerReviews(String sellerId, {int limit = 50}) async =>
      const <Review>[];

  @override
  Future<RatingSummary> getSellerRating(String sellerId) async =>
      RatingSummary.empty;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('pushed screens appear without a slide animation', (
    WidgetTester tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: ThemeData(pageTransitionsTheme: AppTheme.noAnimationTransitions),
        home: const Scaffold(body: Text('A')),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('B'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    final rect = tester.getRect(find.text('B'));
    expect(rect.left, 0);
  });

  testWidgets('producer tile hides rating until it is loaded', (
    WidgetTester tester,
  ) async {
    Future<void> pumpTile(bool loaded) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProducerTile(
            name: 'Naturalny Ogród',
            distance: '',
            rating: '4,1',
            reviews: '26',
            verified: true,
            ratingLoaded: loaded,
          ),
        ),
      ),
    );
    await pumpTile(false);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0,
    );
    await pumpTile(true);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
    expect(find.text('(26)'), findsOneWidget);
  });

  testWidgets('my reviews lists products to review and rates them', (
    WidgetTester tester,
  ) async {
    final repo = _FakeReviewsRepository();
    await tester.pumpWidget(
      RepositoryProvider<ReviewsRepository>.value(
        value: repo,
        child: const MaterialApp(home: Scaffold(body: MyReviewsScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Do oceny'), findsOneWidget);
    expect(find.text('Pomidory malinowe'), findsOneWidget);
    expect(find.text('Zamówienie ORD-1'), findsOneWidget);

    await tester.tap(find.text('Oceń'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Ocena 4 z 5'));
    await tester.pump();
    await tester.tap(find.text('Zapisz opinię'));
    await tester.pumpAndSettle();

    expect(repo.submitted, <String>['p1/o1/4']);
    expect(find.text('Do oceny'), findsNothing);
    expect(find.text('Wystawione opinie'), findsOneWidget);
    expect(find.text('Pomidory malinowe'), findsOneWidget);
  });
}
