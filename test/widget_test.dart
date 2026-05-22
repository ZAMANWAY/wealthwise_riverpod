import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wealthwise_riverpod/main.dart';

void main() {
  testWidgets('renders finance dashboard', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WealthWiseApp()));

    expect(find.text('WealthWise'), findsOneWidget);
    expect(find.text('Available balance'), findsOneWidget);
  });
}
