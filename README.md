# DropChat

Save message templates and send them to any WhatsApp number — including
numbers not in your contacts — without saving them first.

## Running

```bash
flutter pub get
flutter run --dart-define=FLAVOR=dev     # Google test ad units
flutter run --dart-define=FLAVOR=main    # production ad units
```

The flavor defaults to `dev`, so a plain `flutter run` never serves live ads.
Release builds must pass `--dart-define=FLAVOR=main`.

```bash
flutter analyze
flutter test
flutter build appbundle --dart-define=FLAVOR=main
```

Release signing reads `android/key.properties`. Without it the release build
falls back to the debug keystore rather than failing.

## Layout

```
lib/
  ads/          AdMob: consent, banner/native widgets, interstitial and
                app-open managers, and AdPolicy (every ad frequency)
  config/       flavor, preferences, theme + locale managers, package info
  constants/    country dialling codes
  data/         sqflite database, migrations, models, repositories, contacts
  l10n/         .arb sources; generated/ is committed
  pages/        splash, home shell, the two tabs, editor, detail, settings
  services/     phone normalisation and the send flow
  widgets/      shared UI
```

### Regenerating localizations

```bash
flutter gen-l10n
```

Strings live in `lib/l10n/app_en.arb` and `app_id.arb`. Untranslated keys are
listed in `l10n_missing.txt` after a run; it should stay `{}`.

### Ad frequencies

All of them are constants in `lib/ads/ad_policy.dart` — banner interval,
interstitial cadence, and the on/off switches for the pinned native slots.
They ship deliberately conservative (banner every 6 rows, interstitial every
3rd send) to stay clear of AdMob "ad heavy" enforcement while the listing is
young. Raising them is a one-line change per value.

## Database

sqflite, currently schema version 2.

- `messages` — saved templates, plus `last_number_id` / `send_count` /
  `last_sent_at` for the resend shortcut
- `numbers` — canonical E.164 numbers with labels and contact links
- `send_history` — one row per send, holding `body_snapshot`, the text as
  actually sent, so a number's history stays truthful after the message is
  edited

Migrations live in `lib/data/migrations.dart`. `onCreate` replays `createV1`
then every upgrade, so fresh and upgraded installs converge on identical
schemas — `test/data/migration_test.dart` asserts exactly that, along with
v1 data surviving the upgrade.

Foreign keys are enabled in `onConfigure`. Without that sqflite silently
ignores every `ON DELETE` clause.

## Contacts

Two-way sync is **opt-in**, off by default, behind a toggle in Settings.
Permission is requested only when the user turns it on or saves a number,
never at startup, and a prominent disclosure dialog is shown first.

**Play Console:** the Data Safety form must declare Contacts as *accessed on
device, not collected and not shared*. Contact data is only read to label
saved numbers and never leaves the device.

## Platform status

Android is complete. **iOS has not been updated in this pass** and needs the
following before it can ship:

- `ios/Runner/Info.plist`: still says "Onetap"; add `GADApplicationIdentifier`
  (missing this **crashes on launch** once ads initialise), `SKAdNetworkItems`,
  `NSUserTrackingUsageDescription`, `NSContactsUsageDescription`, and
  `LSApplicationQueriesSchemes` for `whatsapp`; restrict orientations to
  portrait to match the Dart lock
- `ios/Runner/AppDelegate.swift`: no `FlutterNativeAdFactory` is registered, so
  every native ad slot renders empty
- `ios/Podfile`: no platform floor is set; needs `platform :ios, '14.0'`

## Known limitations

- `PhoneNormalizer` uses a heuristic to spot a duplicated country code. A
  national number that genuinely begins with its own country code (an Indian
  `9123…` under `+91`) is read as international. Impossible for the primary
  market — Indonesian mobile numbers start with 8 — and documented with a test.
  Swap in `libphonenumber` if other locales become important.
- `FormattedText` does not handle nested markers spanning each other,
  multi-line spans, or WhatsApp's triple-backtick block, so the preview can
  disagree with WhatsApp's own rendering in those cases.
- The app can only observe that WhatsApp was *opened* with the message
  prefilled. Whether the user then tapped send is not knowable, which is why
  the UI says "Opened in WhatsApp" rather than "Sent".
