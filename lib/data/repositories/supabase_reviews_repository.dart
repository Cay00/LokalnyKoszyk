import 'package:lokalny_koszyk/core/media/product_image_url.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseReviewsRepository implements ReviewsRepository {
  const SupabaseReviewsRepository(this._supabase);

  final SupabaseClient _supabase;

  String _requireUserId() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      throw StateError('Brak zalogowanego użytkownika.');
    }
    return userId;
  }

  @override
  Future<List<Review>> getMyReviews() async {
    final userId = _requireUserId();

    final rows = await _supabase
        .from('reviews')
        .select(
          'id, product_id, order_id, rating, comment, created_at, products(name)',
        )
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>).map<Review>((dynamic row) {
      final map = Map<String, dynamic>.from(row as Map);
      final product = map['products'] is Map
          ? Map<String, dynamic>.from(map['products'] as Map)
          : const <String, dynamic>{};
      return Review(
        id: (map['id'] ?? '').toString(),
        productId: (map['product_id'] ?? '').toString(),
        productName: (product['name'] ?? 'Produkt').toString(),
        rating: (map['rating'] as num?)?.toInt() ?? 0,
        comment: (map['comment'] ?? '').toString(),
        createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()),
        orderId: map['order_id']?.toString(),
        isMine: true,
      );
    }).toList();
  }

  @override
  Future<void> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    String? comment,
  }) async {
    await _supabase.rpc(
      'submit_product_review',
      params: <String, dynamic>{
        'p_product_id': productId,
        'p_order_id': orderId,
        'p_rating': rating,
        'p_comment': comment,
      },
    );
  }

  @override
  Future<void> deleteMyReview(String reviewId) async {
    final userId = _requireUserId();
    await _supabase
        .from('reviews')
        .delete()
        .eq('id', reviewId)
        .eq('user_id', userId);
  }

  @override
  Future<List<ProductToReview>> getProductsToReview() async {
    final userId = _requireUserId();
    final orderRows = await _supabase
        .from('orders')
        .select(
          'id, order_number, created_at, '
          'order_items(product_id, products(name, product_images(path, is_main, position)))',
        )
        .eq('user_id', userId)
        .inFilter('status', <String>['delivered', 'received'])
        .order('created_at', ascending: false);

    final reviewedRows = await _supabase
        .from('reviews')
        .select('product_id')
        .eq('user_id', userId);
    final reviewed = (reviewedRows as List<dynamic>)
        .whereType<Map>()
        .map((Map r) => (r['product_id'] ?? '').toString())
        .toSet();

    final result = <String, ProductToReview>{};
    for (final Map order in (orderRows as List<dynamic>).whereType<Map>()) {
      final orderId = (order['id'] ?? '').toString();
      final orderNumber = (order['order_number'] ?? orderId).toString();
      final items = order['order_items'];
      if (items is! List) continue;
      for (final Map item in items.whereType<Map>()) {
        final productId = (item['product_id'] ?? '').toString();
        if (productId.isEmpty ||
            reviewed.contains(productId) ||
            result.containsKey(productId)) {
          continue;
        }
        final product = item['products'] is Map
            ? Map<String, dynamic>.from(item['products'] as Map)
            : const <String, dynamic>{};
        result[productId] = ProductToReview(
          productId: productId,
          productName: (product['name'] ?? 'Produkt').toString(),
          orderId: orderId,
          orderNumber: orderNumber,
          imagePath: pickMainImagePath(product['product_images']),
        );
      }
    }
    return result.values.toList();
  }

  @override
  Future<List<Review>> getProductReviews(
    String productId, {
    int limit = 50,
  }) async {
    final rows = await _supabase.rpc(
      'get_product_reviews',
      params: <String, dynamic>{'p_product_id': productId, 'p_limit': limit},
    );
    return _reviewsFromRpc(rows);
  }

  @override
  Future<List<Review>> getSellerReviews(
    String sellerId, {
    int limit = 50,
  }) async {
    final rows = await _supabase.rpc(
      'get_seller_reviews',
      params: <String, dynamic>{'p_seller_id': sellerId, 'p_limit': limit},
    );
    return _reviewsFromRpc(rows);
  }

  @override
  Future<RatingSummary> getSellerRating(String sellerId) async {
    final rows = await _supabase.rpc(
      'get_seller_rating',
      params: <String, dynamic>{'p_seller_id': sellerId},
    );
    final list = rows is List ? rows : <dynamic>[rows];
    if (list.isEmpty || list.first is! Map) return RatingSummary.empty;
    final map = Map<String, dynamic>.from(list.first as Map);
    return RatingSummary(
      average:
          (map['average_rating'] as num?)?.toDouble() ??
          double.tryParse('${map['average_rating']}') ??
          0,
      count: (map['reviews_count'] as num?)?.toInt() ?? 0,
    );
  }

  List<Review> _reviewsFromRpc(dynamic rows) {
    if (rows is! List) return const <Review>[];
    return rows.whereType<Map>().map<Review>((Map row) {
      final map = Map<String, dynamic>.from(row);
      return Review(
        id: (map['id'] ?? '').toString(),
        productId: (map['product_id'] ?? '').toString(),
        productName: (map['product_name'] ?? 'Produkt').toString(),
        rating: (map['rating'] as num?)?.toInt() ?? 0,
        comment: (map['comment'] ?? '').toString(),
        createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()),
        authorName: map['author_name']?.toString(),
        isMine: map['is_mine'] == true,
      );
    }).toList();
  }
}
