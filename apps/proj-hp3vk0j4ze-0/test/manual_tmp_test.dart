import 'package:carspot/main.dart';
import 'package:carspot/state/car_spot_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> usePhone(
    WidgetTester tester, {
    double textScale = 1.35,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  testWidgets('tabs render at 135 percent in light and dark', (tester) async {
    await usePhone(tester);
    final controller = CarSpotController(
      clock: () => DateTime(2026, 12, 15, 10),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(CarSpotApp(controller: controller));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved spots'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Walk back'), findsWidgets);
    expect(find.text('Start walking'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Park'));
    await tester.pumpAndSettle();
    expect(find.text('Guide me back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('walking can start, pause, resume, and arrive', (tester) async {
    await usePhone(tester);
    final controller = CarSpotController(
      clock: () => DateTime(2026, 12, 15, 10),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(CarSpotApp(controller: controller));
    await tester.pumpAndSettle();

    await scrollAndTap(
      tester,
      find.byKey(const Key('guide-me-back-button')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start walking'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-google-maps')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-google-maps')), findsOneWidget);
    expect(find.byKey(const Key('open-apple-maps')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('walk-toggle-button')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('walk-toggle-button')));
    await tester.pump();
    expect(controller.isGuiding, isTrue);
    expect(find.text('Pause walk'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(controller.guideStep, 3);

    await tester.tap(find.byKey(const Key('walk-toggle-button')));
    await tester.pump();
    expect(controller.isGuiding, isFalse);
    expect(find.text('Resume walk'), findsOneWidget);
    final pausedStep = controller.guideStep;
    await tester.pump(const Duration(seconds: 2));
    expect(controller.guideStep, pausedStep);

    await tester.tap(find.byKey(const Key('walk-toggle-button')));
    await tester.pump();
    expect(find.text('Pause walk'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect(controller.hasArrived, isTrue);
    expect(controller.progress, 1.0);
    expect(find.textContaining("You're back at"), findsOneWidget);
    expect(find.text('Walk it again'), findsOneWidget);
    expect(find.text('Start over'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one tap save, edit sheet, delete and undo', (tester) async {
    await usePhone(tester);
    final controller = CarSpotController(
      clock: () => DateTime(2026, 12, 15, 10),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(CarSpotApp(controller: controller));
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.byKey(const Key('save-new-spot-button')));
    await tester.pumpAndSettle();
    expect(controller.spots.length, 4);
    expect(controller.activeSpot?.label, 'My parking spot');
    expect(find.text('My parking spot'), findsOneWidget);
    expect(find.text('Add details'), findsNWidgets(2));
    expect(find.text('Make it easier to find'), findsOneWidget);

    await scrollAndTap(
      tester,
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('Add details'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Edit spot details'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Union Square Garage',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Level 3 · Bay 302',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Garage'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Save details'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save details'));
    await tester.pumpAndSettle();

    expect(controller.activeSpot?.label, 'Union Square Garage');
    expect(controller.activeSpot?.detail, 'Level 3 · Bay 302');
    expect(find.text('Union Square Garage'), findsOneWidget);
    expect(find.text('Level 3 · Bay 302'), findsOneWidget);
    expect(find.text('Make it easier to find'), findsNothing);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('4 spots saved'), findsOneWidget);
    expect(find.text('Union Square Garage'), findsOneWidget);

    final menu = find.byTooltip('Options for Union Square Garage');
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove spot'));
    await tester.pumpAndSettle();
    expect(
      controller.spots.any((spot) => spot.label == 'Union Square Garage'),
      isFalse,
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      controller.spots.any((spot) => spot.label == 'Union Square Garage'),
      isTrue,
    );
    expect(controller.activeSpot?.label, 'Union Square Garage');
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty states lead into the first save', (tester) async {
    await usePhone(tester);
    final controller = CarSpotController(
      clock: () => DateTime(2026, 12, 15, 10),
    );
    for (final spot in controller.spots) {
      controller.removeSpot(spot.id);
    }
    addTearDown(controller.dispose);
    await tester.pumpWidget(CarSpotApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('Park. Tap. Done.'), findsOneWidget);
    expect(find.byKey(const Key('save-spot-button')), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('No saved spots yet'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('No walk in progress'), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('save-spot-button')));
    await tester.pumpAndSettle();
    expect(controller.activeSpot, isNotNull);
    expect(find.text('Start walking'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 spot saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how it works sheet opens and closes', (tester) async {
    await usePhone(tester);
    final controller = CarSpotController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(CarSpotApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('How CarSpot works'));
    await tester.pumpAndSettle();
    expect(find.text('How CarSpot works'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Preview mode'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Preview mode'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Got it'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('How CarSpot works'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
