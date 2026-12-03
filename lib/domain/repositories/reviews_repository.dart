import 'package:lokalny_koszyk/domain/models/review.dart';

abstract class ReviewsRepository {
  Future<List<Review>> getMyReviews();

  Future<void> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  });

  Future<void> deleteMyReview(String reviewId);

  Future<List<ProductToReview>> getProductsToReview();

  Future<List<Review>> getProductReviews(String productId, {int limit = 50});

  Future<List<Review>> getSellerReviews(String sellerId, {int limit = 50});

  Future<RatingSummary> getSellerRating(String sellerId);
}
