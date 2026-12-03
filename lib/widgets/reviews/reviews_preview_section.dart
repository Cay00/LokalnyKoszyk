import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/screens/reviews/reviews_list_screen.dart';
import 'package:lokalny_koszyk/widgets/common/section_header.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_tile.dart';

class ReviewsPreviewSection extends StatefulWidget {
  const ReviewsPreviewSection({
    super.key,
    required this.title,
    required this.listTitle,
    required this.loader,
    this.showProductName = false,
    this.previewCount = 3,
    this.emptyText = 'Nikt jeszcze nie wystawił opinii.',
    this.onSummary,
  });

  final String title;
  final String listTitle;
  final Future<List<Review>> Function() loader;
  final bool showProductName;
  final int previewCount;
  final String emptyText;
  final ValueChanged<RatingSummary>? onSummary;

  @override
  State<ReviewsPreviewSection> createState() => _ReviewsPreviewSectionState();
}

class _ReviewsPreviewSectionState extends State<ReviewsPreviewSection> {
  late Future<List<Review>> _future = _run();

  Future<List<Review>> _run() async {
    final reviews = await widget.loader();
    widget.onSummary?.call(summarizeReviews(reviews));
    return reviews;
  }

  void _reload() => setState(() => _future = _run());

  Future<void> _openAll() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewsListScreen(
          title: widget.listTitle,
          loader: widget.loader,
          showProductName: widget.showProductName,
          emptyText: widget.emptyText,
        ),
      ),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Review>>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<List<Review>> snapshot) {
        final reviews = snapshot.data ?? const <Review>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionHeader(
              title: widget.title,
              titleCount: snapshot.hasData ? reviews.length : null,
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState != ConnectionState.done)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Nie udało się wczytać opinii.',
                      style: AppTypography.normal,
                    ),
                  ),
                  TextButton(onPressed: _reload, child: const Text('Ponów')),
                ],
              )
            else if (reviews.isEmpty)
              Text(widget.emptyText, style: AppTypography.normal)
            else ...<Widget>[
              RatingSummaryBadge(summary: summarizeReviews(reviews)),
              const SizedBox(height: 8),
              for (final Review review in reviews.take(widget.previewCount))
                ReviewTile(
                  review: review,
                  showProductName: widget.showProductName,
                ),
              if (reviews.length > widget.previewCount)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _openAll,
                    child: Text('Zobacz wszystkie (${reviews.length})'),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
