import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/domain/repositories/reviews_repository.dart';
import 'package:lokalny_koszyk/widgets/common/app_notification.dart';
import 'package:lokalny_koszyk/widgets/common/default_screen.dart';
import 'package:lokalny_koszyk/widgets/common/product_photo.dart';
import 'package:lokalny_koszyk/widgets/common/section_header.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_sheet.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_tile.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  bool _loading = true;
  String? _error;
  List<Review> _reviews = const <Review>[];
  List<ProductToReview> _toReview = const <ProductToReview>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _reviews.isEmpty && _toReview.isEmpty;
      _error = null;
    });
    final repo = context.read<ReviewsRepository>();
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        repo.getMyReviews(),
        repo.getProductsToReview(),
      ]);
      if (!mounted) return;
      setState(() {
        _reviews = results[0] as List<Review>;
        _toReview = results[1] as List<ProductToReview>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Nie udało się wczytać opinii: $e';
        _loading = false;
      });
    }
  }

  Future<void> _rate(ProductToReview item) async {
    final repo = context.read<ReviewsRepository>();
    final saved = await showReviewSheet(
      context,
      productName: item.productName,
      onSubmit: (int rating, String comment) => repo.submitReview(
        productId: item.productId,
        orderId: item.orderId,
        rating: rating,
        comment: comment,
      ),
    );
    if (!saved || !mounted) return;
    await _load();
    if (!mounted) return;
    showAppNotification(context, 'Dziękujemy za opinię.');
  }

  Future<void> _edit(Review review) async {
    final orderId = review.orderId;
    if (orderId == null || orderId.isEmpty) return;
    final repo = context.read<ReviewsRepository>();
    final saved = await showReviewSheet(
      context,
      productName: review.productName,
      initialRating: review.rating,
      initialComment: review.comment,
      onSubmit: (int rating, String comment) => repo.submitReview(
        productId: review.productId,
        orderId: orderId,
        rating: rating,
        comment: comment,
      ),
    );
    if (!saved || !mounted) return;
    await _load();
    if (!mounted) return;
    showAppNotification(context, 'Zapisano zmiany w opinii.');
  }

  Future<void> _delete(Review review) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Usunąć opinię?'),
        content: Text('Opinia o „${review.productName}” zostanie usunięta.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await context.read<ReviewsRepository>().deleteMyReview(review.id);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      showAppNotification(context, 'Usunięto opinię.');
    } catch (e) {
      if (!mounted) return;
      showAppNotification(context, 'Nie udało się usunąć opinii: $e');
    }
  }

  Widget _reviewActions(Review review) {
    final canEdit = (review.orderId ?? '').isNotEmpty;
    return PopupMenuButton<String>(
      tooltip: 'Opcje opinii',
      icon: const Icon(Icons.more_vert, size: 20),
      onSelected: (String value) {
        if (value == 'edit') _edit(review);
        if (value == 'delete') _delete(review);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        if (canEdit)
          const PopupMenuItem<String>(value: 'edit', child: Text('Edytuj')),
        const PopupMenuItem<String>(value: 'delete', child: Text('Usuń')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultScreen(
      title: 'Moje opinie',
      onBack: widget.onBack,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: DefaultScreen.bodyPadding(context),
          children: <Widget>[
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Text(_error!, style: AppTypography.normal)
            else ...<Widget>[
              if (_toReview.isNotEmpty) ...<Widget>[
                SectionHeader(
                  title: 'Do oceny',
                  titleCount: _toReview.length,
                ),
                const SizedBox(height: 8),
                for (final ProductToReview item in _toReview)
                  _ToReviewTile(item: item, onRate: () => _rate(item)),
                const SizedBox(height: 16),
              ],
              SectionHeader(
                title: 'Wystawione opinie',
                titleCount: _reviews.length,
              ),
              const SizedBox(height: 8),
              if (_reviews.isEmpty)
                Text(
                  _toReview.isEmpty
                      ? 'Nie masz jeszcze żadnych opinii. Po odebraniu zamówienia produkty pojawią się tutaj do oceny.'
                      : 'Nie masz jeszcze wystawionych opinii. Oceń produkty z listy powyżej.',
                  style: AppTypography.normal,
                )
              else ...<Widget>[
                RatingSummaryBadge(summary: summarizeReviews(_reviews)),
                const SizedBox(height: 12),
                for (final Review review in _reviews)
                  ReviewTile(
                    review: review,
                    showProductName: true,
                    showAuthor: false,
                    trailing: _reviewActions(review),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ToReviewTile extends StatelessWidget {
  const _ToReviewTile({required this.item, required this.onRate});

  final ProductToReview item;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox(
              width: 56,
              height: 56,
              child: ProductPhoto(path: item.imagePath, cacheWidth: 170),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.normalBold,
                ),
                const SizedBox(height: 2),
                Text(
                  'Zamówienie ${item.orderNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onRate,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.textPrimary,
              visualDensity: VisualDensity.compact,
              textStyle: AppTypography.normalBold,
            ),
            child: const Text('Oceń'),
          ),
        ],
      ),
    );
  }
}
