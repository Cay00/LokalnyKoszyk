import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';
import 'package:lokalny_koszyk/widgets/common/app_notification.dart';
import 'package:lokalny_koszyk/widgets/common/app_text_field.dart';
import 'package:lokalny_koszyk/widgets/common/primary_action_button.dart';
import 'package:lokalny_koszyk/widgets/reviews/rating_stars.dart';

Future<bool> showReviewSheet(
  BuildContext context, {
  required String productName,
  required Future<void> Function(int rating, String comment) onSubmit,
  int initialRating = 5,
  String initialComment = '',
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) => ReviewSheet(
      productName: productName,
      initialRating: initialRating,
      initialComment: initialComment,
      onSubmit: onSubmit,
    ),
  );
  return saved == true;
}

class ReviewSheet extends StatefulWidget {
  const ReviewSheet({
    super.key,
    required this.productName,
    required this.initialRating,
    required this.initialComment,
    required this.onSubmit,
  });

  final String productName;
  final int initialRating;
  final String initialComment;
  final Future<void> Function(int rating, String comment) onSubmit;

  @override
  State<ReviewSheet> createState() => ReviewSheetState();
}

class ReviewSheetState extends State<ReviewSheet> {
  late int _rating = widget.initialRating.clamp(1, 5);
  late final TextEditingController _comment = TextEditingController(
    text: widget.initialComment,
  );
  bool _saving = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await widget.onSubmit(_rating, _comment.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      showAppNotification(context, 'Nie udało się zapisać opinii: $e');
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Opinia: ${widget.productName}', style: AppTypography.header),
          const SizedBox(height: 12),
          Center(
            child: RatingStars(
              rating: _rating,
              size: 32,
              onChanged: _saving
                  ? null
                  : (int value) => setState(() => _rating = value),
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _comment,
            label: 'Komentarz (opcjonalnie)',
            hint: 'Co warto wiedzieć o produkcie?',
            maxLines: 4,
            enabled: !_saving,
          ),
          const SizedBox(height: 16),
          PrimaryActionButton(
            label: _saving ? 'Zapisywanie…' : 'Zapisz opinię',
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
