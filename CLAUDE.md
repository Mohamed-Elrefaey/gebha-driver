# Gebha driver

The app of Gebha's drivers in Egypt, in Arabic and English (Flutter + Firebase, app id
`online.gebha.driver`, Dart package `gebha_driver`). It was split from the
`gebha` repo on 2026-12-29.

The customer app and the whole backend (Cloud Functions, Firestore and Storage
rules, indexes, `docs/schema.md`, `docs/functions.md`) live in the `gebha` repo.
On the owner's machine it is the folder `../gebha app`. The two apps share no
code. A change to a function's contract or to a document's fields starts there.

**This repo is public.** Never write secrets, keys, real phone numbers or
business details in it. Keys are in the git-ignored `secrets/driver.json`.

## Working with the owner

- Reply in Egyptian Arabic. The Arabic UI text is Egyptian too.
- Tasks are in the Jira project `GEB`; status and handoff notes are in the
  `docs` of the `gebha` repo.
- Cubits use `BaseState<T>?` directly. Do not add per-screen state classes.
- Ask before publishing anything.

## Commands

```
flutter pub get
dart run build_runner build     # after adding or changing an @injectable class
flutter gen-l10n                # after changing a text in lib/l10n/*.arb
flutter analyze
flutter test
flutter build apk --debug       # the prod flavor
flutter run --dart-define-from-file=secrets/driver.json   # with the map of the order's route
flutter run   # without it, only the list of stops; photos and the server come from appConfig/trial, see docs/trial_server.md of gebha
python tool/build_icons.py      # launcher icons, needs Pillow
# The support sheet shows a phone and email only when a build gets them with
# --dart-define=SUPPORT_PHONE=... --dart-define=SUPPORT_EMAIL=...
```

`codemagic.yaml` builds an unsigned `.ipa`, started by hand in Codemagic.

## Conventions

- Features are in `lib/features`, in the layers data, domain and presentation.
  Only data source implementations touch Firebase; repos turn exceptions into
  messages for the user.
- DI is get_it + injectable.
- Import `package:material_ui/material_ui.dart`, not `flutter/material.dart`.
- Messages show at the top with `AppToast.show`, never in a `SnackBar`.
- Every text is in `lib/l10n/app_ar.arb` and `app_en.arb`, never in the code; a test
  checks it. Widgets read `context.l10n`; code without a context reads `texts` from
  `core/l10n/app_texts.dart`. `LocaleCubit` holds the language, Arabic until the driver
  chooses. Wrap numbers, phones and codes in `ltr()`, and use start and end, not left
  and right. Notifications come from the server in both languages: the inbox shows the
  one of the app, and a push has the `language` saved with the device.
- Addresses come in Arabic. Show them with `PlaceTexts.show`, which has the English names of
  the known places in `assets/data/english_names.json`. `tool/build_places.py` of `gebha`
  writes that file, without names of people or homes, because this repo is public.
- Names of collections, fields and photo paths are in `core/constants/backend_names.dart`.
- The 320 px tests loop over `screenVariants`: both themes in Arabic, and English.
- Photos and callables need `TrialConfig.settings()`. It throws `unavailable` when neither the
  server nor the phone has them, so nothing is sent to parts of Firebase that are not there.
- The driver's own photo is `photo` of `users/{uid}`, shared with the customer app.
- The route of a buy or pickup order is planned on the phone: `shortest_path.dart` and
  `order_route.dart` in `features/orders/domain/entities`. Distances are straight lines, so
  the UI says approximately. The server knows nothing about single shops, so the ones the
  driver ticked are saved on the phone only (`VisitedStops`).
- The map is behind `RouteMap`. Its tiles are TomTom's, and need `TOMTOM_MAPS_KEY`
  from `--dart-define`. Never write the key; without it the map is hidden.
- Directions go through `PhoneApps` and `MapLinks`: Apple Maps on an iPhone, Google Maps on
  Android, then the browser. They only use `launchUrl`, so neither manifest lists the apps.
- `PresenceReporter` writes `presence/{uid}_driver` while the app is open, with the place only
  while the driver is online and has allowed the location before. It never asks.
- Money is an integer number of piasters.
- Days that the server counts are Cairo's: `core/utils/cairo_time.dart`.
- `DebtCubit` compares what the driver owes with `settings/wallet`, as `driver_debt.ts` of
  `gebha` does. When that document cannot be read, only the amount shows. `/deposit` sends
  `requestMyDeposit`, and `/earnings` shows `getMyEarnings` (366 days at most).
- `features/support` is the chat with the team about no order, from the account («كلّم الدعم»). It
  shares the widgets and the outbox of `features/chat`, and always sends with `startSupportChat`,
  which finds the open chat or starts one. A closed chat is only read.
- Photos come from the camera only, except the driver's own photo and the proof of a payment
  to the company, which is usually a screenshot: `PhotoCamera.pick`.
- `features/fleet` is for Gebha's own drivers, role `fleetDriver`, who sign in with the code of a
  shift and see `ShiftScreen` in place of the tabs. Its login button shows only when the public
  `appConfig/fleet` says so. The contract is `docs/fleet_api.md` of `gebha`; keep its numbers out
  of this repo. The session ends only when the server says so, never because the phone is offline.
- The form of a pickup or a return, its photos and the work that waits for the server are in the
  app's own folder (`ShiftOutbox`) until the server has them or the session ends. Those photos go
  only to the private place that the server signs (`createFleetPhotoUpload`), never through
  `PhotoUploader`.
- After the pickup, `ShiftWorkday` shows the orders, the money and the emergency, by
  `docs/fleet_api_b.md` of `gebha`. The server adds up every sum (`getShiftMoney`): the app never does.
  Such a driver opens the order screens too, may give an order back before it is prepared, and has no
  support chat or complaint.
- Expenses, approval requests, cash handed in and emergencies are `ShiftTask`s: one file each in the
  shift's folder (`ShiftTaskOutbox`), sent oldest first with the same `requestId` until the server
  answers. What it refuses stays until the driver removes it.
- `ShiftPlacesCubit` follows the vehicle from the pickup to the confirmed return, by
  `docs/fleet_api_c.md` of `gebha`, only while the app is open. Each point is a line in the
  shift's folder (`PlaceStore`), goes once to `reportPlace`, which also says how long to wait, and
  the whole hour goes to `saveTrackHour` until the server answers. The server writes the customer's
  `tracking/driver` from it, so this app does not write it for such a driver.
- Tests use hand-written fakes.

## Firebase

One project and one database with the customer app, `gebha-14`. The app is registered in
it for Android and iOS, for the `prod` flavor only. Phone sign-in on Android also needs
the SHA fingerprints of the signing key in the console, not added yet.
