import 'package:lokalny_koszyk/core/formatting/pennies.dart';
import 'package:lokalny_koszyk/domain/models/user_stats.dart';
import 'package:lokalny_koszyk/domain/repositories/stats_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStatsRepository implements StatsRepository {
  const SupabaseStatsRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<SellerStats> getMySellerStats() async {
    final map = await _singleRow('get_my_seller_stats');
    return SellerStats(
      activeProducts: _int(map['active_products']),
      ordersTotal: _int(map['orders_total']),
      ordersPending: _int(map['orders_pending']),
      ordersCompleted: _int(map['orders_completed']),
      ordersRejected: _int(map['orders_rejected']),
      revenueCompleted: plnFromPennies(parsePennies(map['revenue_completed'])),
      itemsSold: _double(map['items_sold']),
      averageRating: _double(map['average_rating']),
      reviewsCount: _int(map['reviews_count']),
      reviewsLast30Days: _int(map['reviews_last_30_days']),
    );
  }

  @override
  Future<BuyerStats> getMyBuyerStats() async {
    final map = await _singleRow('get_my_buyer_stats');
    return BuyerStats(
      ordersTotal: _int(map['orders_total']),
      ordersInProgress: _int(map['orders_in_progress']),
      ordersCompleted: _int(map['orders_completed']),
      totalSpent: plnFromPennies(parsePennies(map['total_spent'])),
      reviewsWritten: _int(map['reviews_written']),
      productsToReview: _int(map['products_to_review']),
    );
  }

  Future<Map<String, dynamic>> _singleRow(String fn) async {
    final rows = await _supabase.rpc(fn);
    final list = rows is List ? rows : <dynamic>[rows];
    if (list.isEmpty || list.first is! Map) return const <String, dynamic>{};
    return Map<String, dynamic>.from(list.first as Map);
  }

  static int _int(dynamic v) {
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  static double _double(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }
}
