# Gebha driver

The Arabic-only app of Gebha's drivers in Egypt (Flutter + Firebase, app id
`online.gebha.driver`, Dart package `gebha_driver`). It was split from the
`gebha` repo on 2026-12-29.

The customer app and the whole backend (Cloud Functions, Firestore and Storage
rules, indexes, `docs/schema.md`, `docs/functions.md`) live in the `gebha` repo.
On the owner's machine it is the folder `../gebha app`. The two apps share no
code. A change to a function's contract or to a document's fields starts there.

**This repo is public.** Never write secrets, keys, real phone numbers or
business details in it. Keys are in the git-ignored `secrets/driver.json`.

## Working with the owner

- Reply in Egyptian Arabic. UI text is Egyptian Arabic too.
- Tasks are in the Jira project `GEB`; status and handoff notes are in the
  `docs` of the `gebha` repo.
- Cubits use `BaseState<T>?` directly. Do not add per-screen state classes.
- Ask before publishing anything.

## Commands

```
flutter pub get
dart run build_runner build     # after adding or changing an @injectable class
flutter analyze
flutter test
flutter build apk --debug       # the prod flavor
flutter run   # photos and the server come from appConfig/trial, see docs/trial_server.md of gebha
python tool/build_icons.py      # launcher icons, needs Pillow
```

`codemagic.yaml` builds an unsigned `.ipa`, started by hand in Codemagic.

## Conventions

- Features are in `lib/features`, in the layers data, domain and presentation.
  Only data source implementations touch Firebase; repos turn exceptions into
  Arabic messages.
- DI is get_it + injectable.
- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`.
- Messages show at the top with `AppToast.show`, never in a `SnackBar`.
- Money is an integer number of piasters.
- Tests use hand-written fakes.

## Firebase

One project and one database with the customer app, `gebha-14`. The app is registered in
it for Android and iOS, for the `prod` flavor only. Phone sign-in on Android also needs
the SHA fingerprints of the signing key in the console, not added yet.
