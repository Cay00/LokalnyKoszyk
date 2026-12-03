import 'package:lokalny_koszyk/core/formatting/entity_keys.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';

class SellerRatingCache {
  SellerRatingCache._();

  static final Map<String, RatingSummary> _cache = <String, RatingSummary>{};

  static RatingSummary? peek(String? sellerId) {
    final id = sellerId?.trim() ?? '';
    if (id.isEmpty) return null;
    return _cache[normalizeUuidKey(id)];
  }

  static Future<RatingSummary> load(
    ReviewsRepository repository,
    String sellerId,
  ) async {
    final summary = await repository.getSellerRating(sellerId.trim());
    _cache[normalizeUuidKey(sellerId)] = summary;
    return summary;
  }

  static void clear() => _cache.clear();
}
