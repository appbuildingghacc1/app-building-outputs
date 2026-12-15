import 'package:flutter/widgets.dart';

import 'car_spot_controller.dart';

class CarSpotScope extends InheritedNotifier<CarSpotController> {
  const CarSpotScope({
    super.key,
    required CarSpotController controller,
    required super.child,
  }) : super(notifier: controller);

  static CarSpotController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CarSpotScope>();
    assert(scope != null, 'No CarSpotScope found in context.');
    return scope!.notifier!;
  }

  static CarSpotController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CarSpotScope>();
    assert(scope != null, 'No CarSpotScope found in context.');
    return scope!.notifier!;
  }
}
