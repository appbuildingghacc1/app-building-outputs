import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing from the widget tree.');
    return scope!.notifier!;
  }
}
