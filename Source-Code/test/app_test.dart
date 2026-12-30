import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livestock_health_log/app.dart';

void main() {
  testWidgets('app opens to the health dashboard', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: LivestockHealthLogApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Livestock Health'), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });
}
