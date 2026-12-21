import 'package:flutter/material.dart';

import 'habit_store.dart';

/// Provides the [HabitStore] to the widget tree and rebuilds dependents
/// whenever the store changes.
class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing above this context');
    return scope!.notifier!;
  }
}
