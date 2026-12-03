class SellerStats {
  const SellerStats({
    required this.activeProducts,
    required this.ordersTotal,
    required this.ordersPending,
    required this.ordersCompleted,
    required this.ordersRejected,
    required this.revenueCompleted,
    required this.itemsSold,
    required this.averageRating,
    required this.reviewsCount,
    required this.reviewsLast30Days,
  });

  final int activeProducts;
  final int ordersTotal;
  final int ordersPending;
  final int ordersCompleted;
  final int ordersRejected;
  final double revenueCompleted;
  final double itemsSold;
  final double averageRating;
  final int reviewsCount;
  final int reviewsLast30Days;
}

class BuyerStats {
  const BuyerStats({
    required this.ordersTotal,
    required this.ordersInProgress,
    required this.ordersCompleted,
    required this.totalSpent,
    required this.reviewsWritten,
    required this.productsToReview,
  });

  final int ordersTotal;
  final int ordersInProgress;
  final int ordersCompleted;
  final double totalSpent;
  final int reviewsWritten;
  final int productsToReview;
}
