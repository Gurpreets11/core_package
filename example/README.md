# core_package gallery

A one-screen gallery of the `core_package` widgets, with a light/dark
toggle in the app bar. Use it to check UI changes before tagging a release.

## Run

```bash
cd example
flutter create --platforms=android,ios .   # first time only: adds platform folders, keeps lib/
flutter pub get
flutter run
```

## Where things are

- `lib/main.dart`: app, theme config and the light/dark toggle.
- `lib/gallery_page.dart`: one section per widget group (buttons, fields,
  cards, states, dialogs, lists, app bars).
