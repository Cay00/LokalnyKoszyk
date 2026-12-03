import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lokalny_koszyk/domain/models/order_summary.dart';
import 'package:lokalny_koszyk/screens/profile/order_history/order_history_screen.dart';
import 'package:lokalny_koszyk/widgets/common/menu_action_button.dart';
import 'package:lokalny_koszyk/widgets/stats/stats_grid.dart';

OrderSummary _order(String status, double total) => OrderSummary(
  id: status,
  orderNumber: 'LK-$status',
  rawStatus: status,
  totalAmount: total,
  currency: 'PLN',
  createdAt: null,
);

Widget _wrap(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(320, 640),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('order summary counts statuses and completed spend', () {
    final stats = orderSummaryStats(<OrderSummary>[
      _order('placed', 10),
      _order('sent', 20),
      _order('delivered', 30.5),
      _order('received', 4.5),
      _order('rejected', 100),
    ]);
    expect(stats.map((StatItem s) => s.value), <String>[
      '5',
      '2',
      '2',
      '35,00 zł',
    ]);
  });

  testWidgets('menu button shows badge only when count is positive', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(
        const MenuActionButton(
          iconAsset: 'assets/icons/star.svg',
          label: 'Moje opinie',
          badgeCount: 3,
          badgeSemanticsLabel: '3 produkty czekają na ocenę',
        ),
      ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('3 produkty czekają na ocenę')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrap(
        const MenuActionButton(
          iconAsset: 'assets/icons/star.svg',
          label: 'Moje opinie',
          badgeCount: 150,
        ),
      ),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrap(
        const MenuActionButton(
          iconAsset: 'assets/icons/star.svg',
          label: 'Moje opinie',
        ),
      ),
    );
    expect(find.text('0'), findsNothing);
  });
}
