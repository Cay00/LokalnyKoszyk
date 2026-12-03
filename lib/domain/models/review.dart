class Review {
  const Review({
    required this.id,
    required this.productId,
    required this.productName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.orderId,
    this.authorName,
    this.isMine = false,
  });

  final String id;
  final String productId;
  final String productName;
  final int rating;
  final String comment;
  final DateTime? createdAt;
  final String? orderId;
  final String? authorName;
  final bool isMine;
}

class ProductToReview {
  const ProductToReview({
    required this.productId,
    required this.productName,
    required this.orderId,
    required this.orderNumber,
    this.imagePath,
  });

  final String productId;
  final String productName;
  final String orderId;
  final String orderNumber;
  final String? imagePath;
}

class RatingSummary {
  const RatingSummary({required this.average, required this.count});

  static const RatingSummary empty = RatingSummary(average: 0, count: 0);

  final double average;
  final int count;

  bool get hasReviews => count > 0;

  String get averageLabel =>
      hasReviews ? average.toStringAsFixed(1).replaceAll('.', ',') : '—';

  String get countLabel {
    if (count == 1) return '1 opinia';
    final lastDigit = count % 10;
    final lastTwo = count % 100;
    if (lastDigit >= 2 && lastDigit <= 4 && (lastTwo < 12 || lastTwo > 14)) {
      return '$count opinie';
    }
    return '$count opinii';
  }
}
