import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this context.');
    return scope!.notifier!;
  }

  static HabitStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this context.');
    return scope!.notifier!;
  }
}
