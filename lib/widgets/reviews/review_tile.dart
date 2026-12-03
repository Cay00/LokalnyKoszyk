import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/presentation/orders_bloc.dart';
import 'package:lokalny_koszyk/widgets/reviews/rating_stars.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.review,
    this.showProductName = false,
    this.showAuthor = true,
    this.trailing,
  });

  final Review review;
  final bool showProductName;
  final bool showAuthor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final author = (review.authorName ?? '').trim();
    final title = showProductName
        ? review.productName
        : (author.isEmpty ? 'Kupujący' : author);
    final subtitle = showProductName && showAuthor && author.isNotEmpty
        ? author
        : null;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
        border: Border.all(color: AppColors.background),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      review.isMine && !showProductName ? '$title (Ty)' : title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.normalBold,
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              RatingStars(rating: review.rating),
              Text(
                formatOrderDate(review.createdAt),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (review.comment.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(review.comment, style: AppTypography.normal),
          ],
        ],
      ),
    );
  }
}

class RatingSummaryBadge extends StatelessWidget {
  const RatingSummaryBadge({super.key, required this.summary});

  final RatingSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
      ),
      child: Row(
        children: <Widget>[
          Text(
            summary.averageLabel,
            style: AppTypography.header.copyWith(fontSize: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                RatingStars(rating: summary.average.round(), size: 18),
                const SizedBox(height: 4),
                Text(
                  summary.hasReviews ? summary.countLabel : 'Brak opinii',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

RatingSummary summarizeReviews(List<Review> reviews) {
  final rated = reviews.where((Review r) => r.rating > 0).toList();
  if (rated.isEmpty) return RatingSummary.empty;
  final sum = rated.fold<int>(0, (int acc, Review r) => acc + r.rating);
  return RatingSummary(average: sum / rated.length, count: rated.length);
}
