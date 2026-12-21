import 'package:flutter_test/flutter_test.dart';
import 'package:stress_20/app.dart';

void main() {
  testWidgets('app launches and shows today screen', (tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
  });
}
