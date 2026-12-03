import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/domain/models/review.dart';
import 'package:lokalny_koszyk/widgets/common/default_screen.dart';
import 'package:lokalny_koszyk/widgets/reviews/review_tile.dart';

class ReviewsListScreen extends StatefulWidget {
  const ReviewsListScreen({
    super.key,
    required this.title,
    required this.loader,
    this.showProductName = false,
    this.emptyText = 'Brak opinii.',
    this.onBack,
  });

  final String title;
  final Future<List<Review>> Function() loader;
  final bool showProductName;
  final String emptyText;
  final VoidCallback? onBack;

  @override
  State<ReviewsListScreen> createState() => _ReviewsListScreenState();
}

class _ReviewsListScreenState extends State<ReviewsListScreen> {
  bool _loading = true;
  String? _error;
  List<Review> _reviews = const <Review>[];
  int? _ratingFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reviews = await widget.loader();
      if (!mounted) return;
      setState(() {
        _reviews = reviews;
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

  @override
  Widget build(BuildContext context) {
    final filtered = _ratingFilter == null
        ? _reviews
        : _reviews.where((Review r) => r.rating == _ratingFilter).toList();
    return DefaultScreen(
      title: widget.title,
      onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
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
              RatingSummaryBadge(summary: summarizeReviews(_reviews)),
              if (_reviews.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Wszystkie'),
                      selected: _ratingFilter == null,
                      onSelected: (_) => setState(() => _ratingFilter = null),
                    ),
                    for (int star = 5; star >= 1; star--)
                      ChoiceChip(
                        label: Text('$star★'),
                        selected: _ratingFilter == star,
                        onSelected: (_) => setState(() => _ratingFilter = star),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Text(widget.emptyText, style: AppTypography.normal)
              else
                for (final Review review in filtered)
                  ReviewTile(
                    review: review,
                    showProductName: widget.showProductName,
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
