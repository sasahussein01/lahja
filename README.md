# لهجة

Egyptian Arabic in, Moroccan or Algerian Darija out.

A Flutter Android app. You write the way you actually talk, pick a dialect, and
get the translation as native speakers write it.

## What it does

- **Two dialects.** Moroccan Darija and Algerian Darija, switchable in one tap
  with a swap button between them.
- **A real instruction, not a one-liner.** `lib/services/prompt.dart` states the
  job, anchors the register with worked example pairs for each dialect, forbids
  Modern Standard Arabic, keeps names and numbers untouched, and forbids any
  commentary around the answer.
- **A provider chain.** Gemini, then Koscompute, then any third OpenAI-compatible
  provider you point it at. If one is out of quota, refused or offline, the next
  one takes the same text. Keys, base URLs and model names are all editable in
  Settings; no key is compiled into the app.
- **A local cache.** The same text and dialect never costs a second request:
  the stored translation is served and marked as such. "ترجم تاني" forces a
  fresh call.
- **History on the device.** Search, swipe to delete, detail view, offline reuse.
- **Arabic throughout.** Full RTL, IBM Plex Sans Arabic bundled, light and dark.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The APK is built by GitHub Actions on every push to `main`
(`.github/workflows/android.yml`) and published at
`releases/download/apk-latest/lahja.apk`. The release key lives in the repo's
secrets, so each build installs over the previous one.

## Layout

```
lib/
  core/        tokens, theme, providers
  models/      dialect, translation entry
  services/    prompt, translator (OpenAI-compatible client)
  state/       app state: settings, history, the provider chain
  ui/pages/    onboarding, translate, history, detail, settings
  ui/widgets/  shared card, buttons, switch, segmented control, art
test/
  shots_test.dart       renders every screen to test/goldens
  translator_test.dart  endpoint, parsing, error mapping, prompt content
```

Third-party assets and their licences: [THIRD_PARTY_ASSETS.md](THIRD_PARTY_ASSETS.md).
