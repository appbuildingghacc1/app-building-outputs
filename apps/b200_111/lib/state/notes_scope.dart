import 'package:flutter/widgets.dart';

import 'notes_store.dart';

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  static NotesStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
