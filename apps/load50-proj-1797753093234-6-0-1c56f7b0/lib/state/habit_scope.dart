import 'package:flutter/widgets.dart';

import 'habit_controller.dart';

class HabitScope extends InheritedNotifier<HabitController> {
  const HabitScope({
    super.key,
    required HabitController controller,
    required super.child,
  }) : super(notifier: controller);

  static HabitController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found in context');
    return scope!.notifier!;
  }
}
