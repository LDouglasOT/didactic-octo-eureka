import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exnes/main.dart';

void main() {
  testWidgets('applies the charcoal and gold dark palette', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    final theme = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF121212));
    expect(theme.colorScheme.surface, const Color(0xFF1E1E1E));
    expect(theme.colorScheme.onSurface, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.primary, const Color(0xFFE9B949));
    expect(theme.dividerColor, const Color(0xFF303030));
    expect(theme.navigationBarTheme.backgroundColor, const Color(0xFF181818));
  });

  testWidgets('shows demo dashboard and navigates to markets', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    expect(find.text('DEMO ACCOUNT'), findsOneWidget);
    expect(find.text('Total demo balance'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-markets')));
    await tester.pumpAndSettle();

    expect(find.text('Sample quotes · Demo feed'), findsOneWidget);
    expect(find.text('Economic calendar'), findsOneWidget);
    expect(find.text('MARKET INSIGHT · SIMULATED'), findsOneWidget);
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.text('XAUUSD'), findsOneWidget);

    await tester.tap(find.text('Forex'));
    await tester.pumpAndSettle();
    expect(find.text('EURUSD'), findsOneWidget);
    expect(find.text('XAUUSD'), findsNothing);
  });

  testWidgets('records a simulated trade in activity history', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    await tester.tap(find.byKey(const ValueKey('navigation-trade')));
    await tester.pumpAndSettle();
    expect(find.text('Interactive chart · Demo mode'), findsOneWidget);
    expect(find.text('DEMO OHLC · DRAG CHART TO INSPECT'), findsOneWidget);

    await tester.ensureVisible(find.text('Buy BTCUSD'));
    await tester.tap(find.text('Buy BTCUSD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm simulated buy'));
    await tester.pumpAndSettle();

    expect(find.text('Simulated buy added to demo history.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('navigation-activity')));
    await tester.pumpAndSettle();
    expect(find.text('BUY BTCUSD'), findsOneWidget);
    expect(
      find.textContaining('Just now · BTCUSD · simulated'),
      findsOneWidget,
    );
  });

  testWidgets('supports UGX display and simulated deposits', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    await tester.tap(find.byKey(const ValueKey('currency-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('UGX 93,190,313'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('currency-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deposit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text('Confirm demo deposit'));
    await tester.pumpAndSettle();

    expect(find.text('Demo DEPOSIT recorded. No funds moved.'), findsOneWidget);
    expect(find.text('\$25,350.75'), findsOneWidget);
  });

  testWidgets('withdraws and transfers only demo funds', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '300');
    await tester.tap(find.text('Confirm demo withdrawal'));
    await tester.pumpAndSettle();
    expect(find.text('\$24,550.75'), findsOneWidget);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('Confirm demo transfer'));
    await tester.pumpAndSettle();
    expect(find.text('\$24,550.75'), findsOneWidget);
  });

  testWidgets('shows all simulated position states', (tester) async {
    await tester.pumpWidget(const ExnesApp());

    await tester.tap(find.byKey(const ValueKey('navigation-portfolio')));
    await tester.pumpAndSettle();

    expect(find.text('Open 2'), findsOneWidget);
    expect(find.text('Pending 1'), findsOneWidget);
    expect(find.text('Closed 1'), findsOneWidget);

    await tester.ensureVisible(find.text('Close demo position').first);
    await tester.tap(find.text('Close demo position').first);
    await tester.pumpAndSettle();
    expect(find.text('Open 1'), findsOneWidget);
    expect(find.text('Closed 2'), findsOneWidget);
  });
}
