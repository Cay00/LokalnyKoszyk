import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lokalny_koszyk/core/supabase/supabase_client.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_cart_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_discover_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_notifications_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_orders_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_producer_details_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_reviews_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_stats_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_watched_products_repository.dart';
import 'package:lokalny_koszyk/data/repositories/supabase_watched_sellers_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/cart_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/discover_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/notifications_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/orders_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/producer_details_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/stats_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/watched_products_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/watched_sellers_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repozytoria udostępniane w drzewie widgetów przez [RepositoryProvider].
class AppRepositories extends MultiRepositoryProvider {
  AppRepositories({required super.child, super.key})
    : super(
        providers: <RepositoryProvider<dynamic>>[
          RepositoryProvider<SupabaseClient>(create: (_) => supabase),
          RepositoryProvider<DiscoverRepository>(
            create: (context) =>
                SupabaseDiscoverRepository(context.read<SupabaseClient>()),
          ),
          RepositoryProvider<CartRepository>(
            create: (context) =>
                SupabaseCartRepository(context.read<SupabaseClient>()),
          ),
          RepositoryProvider<ProducerDetailsRepository>(
            create: (context) => SupabaseProducerDetailsRepository(
              context.read<SupabaseClient>(),
            ),
          ),
          RepositoryProvider<OrdersRepository>(
            create: (context) =>
                SupabaseOrdersRepository(context.read<SupabaseClient>()),
          ),
          RepositoryProvider<WatchedProductsRepository>(
            create: (context) => SupabaseWatchedProductsRepository(
              context.read<SupabaseClient>(),
            ),
          ),
          RepositoryProvider<WatchedSellersRepository>(
            create: (context) => SupabaseWatchedSellersRepository(
              context.read<SupabaseClient>(),
            ),
          ),
          RepositoryProvider<ReviewsRepository>(
            create: (context) =>
                SupabaseReviewsRepository(context.read<SupabaseClient>()),
          ),
          RepositoryProvider<StatsRepository>(
            create: (context) =>
                SupabaseStatsRepository(context.read<SupabaseClient>()),
          ),
          RepositoryProvider<NotificationsRepository>(
            create: (context) => SupabaseNotificationsRepository(
              context.read<SupabaseClient>(),
            ),
          ),
        ],
      );
}
