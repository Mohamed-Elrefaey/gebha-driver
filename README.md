# Gebha driver

The app of Gebha's drivers, for Android and iOS (Flutter + Firebase).

```
flutter pub get
flutter test
flutter run
```

`codemagic.yaml` builds an unsigned `.ipa` for iPhone, and the Shorebird releases and
patches. A phone gets patches only if its build was made by a Shorebird release.

The street names in `assets/data` come from OpenStreetMap (© OpenStreetMap contributors, ODbL).
