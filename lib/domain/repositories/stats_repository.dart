import 'package:lokalny_koszyk/domain/models/user_stats.dart';

abstract class StatsRepository {
  Future<SellerStats> getMySellerStats();

  Future<BuyerStats> getMyBuyerStats();
}
