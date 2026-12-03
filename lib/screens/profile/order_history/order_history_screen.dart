import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/order_summary.dart';
import 'package:lokalny_koszyk/presentation/my_orders_bloc.dart';
import 'package:lokalny_koszyk/presentation/orders_bloc.dart';
import 'package:lokalny_koszyk/screens/profile/order_history/order_history_tile.dart';
import 'package:lokalny_koszyk/widgets/common/default_screen.dart';
import 'package:lokalny_koszyk/widgets/stats/stats_grid.dart';

const Set<String> _inProgressStatuses = <String>{
  'placed',
  'in_progress',
  'ready_for_pickup',
  'sent',
};

const Set<String> _completedStatuses = <String>{'delivered', 'received'};

List<StatItem> orderSummaryStats(List<OrderSummary> orders) {
  final completed = orders
      .where((OrderSummary o) => _completedStatuses.contains(o.rawStatus))
      .toList();
  final spent = completed.fold<double>(
    0,
    (double sum, OrderSummary o) => sum + o.totalAmount,
  );
  return <StatItem>[
    StatItem(label: 'Wszystkie', value: '${orders.length}'),
    StatItem(
      label: 'W realizacji',
      value:
          '${orders.where((OrderSummary o) => _inProgressStatuses.contains(o.rawStatus)).length}',
    ),
    StatItem(label: 'Zrealizowane', value: '${completed.length}'),
    StatItem(label: 'Wydano (zrealizowane)', value: formatPln(spent)),
  ];
}

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({
    super.key,
    this.onBack,
    this.onOpenOrderDetails,
  });

  final VoidCallback? onBack;
  final ValueChanged<String>? onOpenOrderDetails;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyOrdersBloc, MyOrdersState>(
      builder: (BuildContext context, MyOrdersState state) {
        return DefaultScreen(
          title: 'Moje zamówienia',
          onBack: onBack,
          body: RefreshIndicator(
            onRefresh: () {
              final bloc = context.read<MyOrdersBloc>();
              final done = bloc.stream.firstWhere(
                (MyOrdersState s) => !s.isLoading,
              );
              bloc.add(const MyOrdersLoadRequested());
              return done;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: DefaultScreen.bodyPadding(context),
              children: <Widget>[
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.errorText != null)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          state.errorText!,
                          style: AppTypography.normal,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.read<MyOrdersBloc>().add(
                          const MyOrdersLoadRequested(),
                        ),
                        child: const Text('Ponów'),
                      ),
                    ],
                  )
                else if (state.orders.isEmpty)
                  Text(
                    'Nie masz jeszcze żadnych zamówień.',
                    style: AppTypography.normal,
                  )
                else ...<Widget>[
                  StatsGrid(items: orderSummaryStats(state.orders)),
                  const SizedBox(height: 16),
                  for (final OrderSummary order in state.orders)
                    OrderHistoryTile(
                      orderNumber: order.orderNumber,
                      status: orderStatusLabel(order.rawStatus),
                      date: formatOrderDate(order.createdAt),
                      total: formatMoney(order.totalAmount, order.currency),
                      onTap: onOpenOrderDetails != null
                          ? () => onOpenOrderDetails!(order.id)
                          : null,
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
