import 'package:flutter_test/flutter_test.dart';
import 'package:stress_84/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
