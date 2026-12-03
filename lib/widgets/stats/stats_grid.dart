import 'package:flutter/material.dart';
import 'package:lokalny_koszyk/core/themes/app_theme.dart';

class StatItem {
  const StatItem({required this.label, required this.value});

  final String label;
  final String value;
}

class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key, required this.items});

  final List<StatItem> items;

  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final columns = constraints.maxWidth >= 520 ? 3 : 2;
        final tileWidth =
            (constraints.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: <Widget>[
            for (final StatItem item in items)
              SizedBox(
                width: tileWidth,
                child: _StatTile(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.normal),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              item.value,
              maxLines: 1,
              style: AppTypography.header.copyWith(fontSize: 20),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

class AsyncStatsSection<T> extends StatefulWidget {
  const AsyncStatsSection({
    super.key,
    required this.title,
    required this.loader,
    required this.itemsBuilder,
    this.errorText = 'Nie udało się wczytać statystyk.',
  });

  final String title;
  final Future<T> Function() loader;
  final List<StatItem> Function(T data) itemsBuilder;
  final String errorText;

  @override
  State<AsyncStatsSection<T>> createState() => AsyncStatsSectionState<T>();
}

class AsyncStatsSectionState<T> extends State<AsyncStatsSection<T>> {
  late Future<T> _future = widget.loader();

  Future<void> reload() async {
    final next = widget.loader();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(widget.title, style: AppTypography.header)),
            IconButton(
              tooltip: 'Odśwież',
              onPressed: reload,
              icon: const Icon(Icons.refresh, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FutureBuilder<T>(
          future: _future,
          builder: (BuildContext context, AsyncSnapshot<T> snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Text(widget.errorText, style: AppTypography.caption);
            }
            return StatsGrid(items: widget.itemsBuilder(snapshot.data as T));
          },
        ),
      ],
    );
  }
}

String formatPln(double value) =>
    '${value.toStringAsFixed(2).replaceAll('.', ',')} zł';

String formatQuantity(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(2).replaceAll('.', ',');
}
