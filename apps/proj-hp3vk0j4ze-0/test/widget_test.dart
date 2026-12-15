import 'package:carspot/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CarSpot shows the parked car, route preview, and navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CarSpotApp());
    await tester.pumpAndSettle();

    expect(find.text('CarSpot'), findsWidgets);
    expect(find.text('Market Square Garage'), findsOneWidget);
    expect(find.text('Guide me back'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
