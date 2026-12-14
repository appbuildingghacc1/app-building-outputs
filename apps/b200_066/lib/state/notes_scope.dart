import 'package:flutter/widgets.dart';

import 'notes_controller.dart';

class NotesScope extends InheritedNotifier<NotesController> {
  const NotesScope({
    super.key,
    required NotesController controller,
    required super.child,
  }) : super(notifier: controller);

  static NotesController of(BuildContext context) {
    final NotesScope? scope =
        context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope not found in widget tree');
    return scope!.notifier!;
  }
}
