import 'package:flutter/material.dart';

import 'bank_controller.dart';

class AppScope extends InheritedNotifier<BankController> {
  const AppScope({
    super.key,
    required BankController controller,
    required super.child,
  }) : super(notifier: controller);

  static BankController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context');
    return scope!.notifier!;
  }

  static BankController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context');
    return scope!.notifier!;
  }
}

bool prefersReducedMotion(BuildContext context) {
  final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
  final media = MediaQuery.maybeOf(context);
  return (scope?.notifier?.reduceMotion ?? false) ||
      (media?.disableAnimations ?? false) ||
      (media?.accessibleNavigation ?? false);
}

Duration sodaMotion(BuildContext context, int milliseconds) {
  return Duration(
      milliseconds: prefersReducedMotion(context) ? 0 : milliseconds);
}
