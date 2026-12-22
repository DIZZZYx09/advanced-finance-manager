import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_finance_manager/core/widgets/budget_progress_bar.dart';
import 'package:advanced_finance_manager/core/widgets/empty_state_view.dart';
import 'package:advanced_finance_manager/core/widgets/summary_metric_card.dart';

void main() {
  testWidgets('SummaryMetricCard renders label and formatted value', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SummaryMetricCard(
            label: 'Total Income',
            value: '₦150,000.00',
            icon: Icons.arrow_upward,
            iconColor: Colors.green,
          ),
        ),
      ),
    );

    expect(find.text('Total Income'), findsOneWidget);
    expect(find.text('₦150,000.00'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
  });

  testWidgets('BudgetProgressBar clamps exceeded spending to 1.0', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BudgetProgressBar(spent: 15000, limit: 10000),
        ),
      ),
    );

    final indicator = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(indicator.value, 1.0);
  });

  testWidgets('EmptyStateView triggers action callback when tapped', (tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions',
            message: 'Add your first item',
            actionLabel: 'Add Now',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No transactions'), findsOneWidget);
    await tester.tap(find.text('Add Now'));
    expect(tapped, isTrue);
  });
}