import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/order_details.dart';
import 'package:lokalny_koszyk/domain/repositories/orders_repository.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';
import 'package:lokalny_koszyk/presentation/order_history_detail_bloc.dart';
import 'package:lokalny_koszyk/presentation/orders_bloc.dart';
import 'package:lokalny_koszyk/widgets/common/app_notification.dart';
import 'package:lokalny_koszyk/widgets/common/default_screen.dart';
import 'package:lokalny_koszyk/widgets/common/primary_action_button.dart';
import 'package:lokalny_koszyk/widgets/reviews/rating_stars.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_sheet.dart';

class OrderHistoryDetailScreen extends StatelessWidget {
  const OrderHistoryDetailScreen({
    super.key,
    required this.orderId,
    this.onBack,
  });

  final String orderId;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderHistoryDetailBloc, OrderHistoryDetailState>(
      builder: (BuildContext context, OrderHistoryDetailState state) {
        final order = state.order;
        final orderNumber = order?.orderNumber ?? '';
        final orderStatus = order == null
            ? ''
            : orderStatusLabel(order.rawStatus);
        final orderTotal = order == null
            ? ''
            : formatMoney(order.totalAmount, order.currency);
        final items = order?.items ?? const <OrderDetailsItem>[];
        return DefaultScreen(
          title: orderNumber.isEmpty ? 'Zamówienie' : 'Zamówienie $orderNumber',
          onBack: onBack,
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.errorText != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      state.errorText!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              : ListView(
                  padding: DefaultScreen.bodyPadding(context),
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.normal),
                        border: Border.all(color: AppColors.background),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Status: $orderStatus',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            orderTotal,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (order != null && order.canConfirmReceived) ...<Widget>[
                      const SizedBox(height: 12),
                      _ConfirmReceivedCard(order: order),
                    ],
                    if (order != null && order.canLeaveReviews) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        'Zamówienie zrealizowane — oceń kupione produkty poniżej.',
                        style: AppTypography.caption,
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      'Kupione produkty',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Text(
                        'Brak pozycji w tym zamówieniu.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    else
                      ...items.map(
                        (item) => _OrderProductTile(
                          item: item,
                          currency: order?.currency ?? 'PLN',
                          canReview: order?.canLeaveReviews ?? false,
                          onReview: () => _openReviewSheet(
                            context,
                            order: order!,
                            item: item,
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _openReviewSheet(
    BuildContext context, {
    required OrderDetails order,
    required OrderDetailsItem item,
  }) async {
    final reviewsRepository = context.read<ReviewsRepository>();
    final saved = await showReviewSheet(
      context,
      productName: item.name,
      initialRating: item.myRating ?? 5,
      initialComment: item.myComment ?? '',
      onSubmit: (int rating, String comment) => reviewsRepository.submitReview(
        productId: item.productId,
        orderId: order.id,
        rating: rating,
        comment: comment,
      ),
    );
    if (saved == true && context.mounted) {
      context.read<OrderHistoryDetailBloc>().add(
        const OrderHistoryDetailLoadRequested(),
      );
      showAppNotification(context, 'Dziękujemy za opinię.');
    }
  }
}

class _OrderProductTile extends StatelessWidget {
  const _OrderProductTile({
    required this.item,
    required this.currency,
    required this.canReview,
    required this.onReview,
  });

  final OrderDetailsItem item;
  final String currency;
  final bool canReview;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
        border: Border.all(color: AppColors.background),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${item.quantity} ${item.unit}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    if (item.hasReview) ...<Widget>[
                      const SizedBox(height: 6),
                      RatingStars(rating: item.myRating!, size: 16),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatMoney(item.lineTotal, currency),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (canReview) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onReview,
                child: Text(item.hasReview ? 'Edytuj opinię' : 'Oceń produkt'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfirmReceivedCard extends StatefulWidget {
  const _ConfirmReceivedCard({required this.order});

  final OrderDetails order;

  @override
  State<_ConfirmReceivedCard> createState() => _ConfirmReceivedCardState();
}

class _ConfirmReceivedCardState extends State<_ConfirmReceivedCard> {
  bool _busy = false;

  Future<void> _confirm() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Potwierdzić odbiór?'),
        content: const Text(
          'Zamówienie zostanie oznaczone jako odebrane. '
          'Potem możesz ocenić kupione produkty.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Potwierdzam'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<OrdersRepository>().confirmOrderReceived(
        widget.order.id,
      );
      if (!mounted) return;
      context.read<OrderHistoryDetailBloc>().add(
        const OrderHistoryDetailLoadRequested(),
      );
      showAppNotification(context, 'Dziękujemy! Możesz teraz ocenić produkty.');
    } catch (e) {
      if (!mounted) return;
      showAppNotification(context, 'Nie udało się potwierdzić odbioru: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
        border: Border.all(color: AppColors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Masz już zamówienie? Potwierdź odbiór, aby zakończyć zamówienie i wystawić opinie.',
            style: AppTypography.normal,
          ),
          const SizedBox(height: 12),
          PrimaryActionButton(
            label: _busy ? 'Zapisywanie…' : 'Potwierdzam odbiór',
            onPressed: _busy ? null : _confirm,
          ),
        ],
      ),
    );
  }
}
