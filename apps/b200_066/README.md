# Bound b200_066 — Notes

A simple Material 3 notes app. Browse your notes in a list, tap **Add note** to
create one, tap a note to edit it, or swipe left to delete with undo.

State is kept in memory with a `ChangeNotifier`, so notes reset when the app
restarts. Light and dark themes follow the system setting.

## Run

```sh
flutter pub get
flutter run
```
