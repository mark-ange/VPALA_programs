# LDCU Classroom Monitor

The mobile app is built with Flutter. It keeps classroom reports on the device,
supports JSON backup/restore, and submits confirmed reports to Supabase for
administrators.

## Run on a phone or emulator

1. Install the Flutter SDK and Android Studio (including an Android SDK and
   emulator), then accept the Android SDK licenses with `flutter doctor
   --android-licenses`.
2. From this folder, run `flutter pub get`.
3. Connect an Android phone with USB debugging enabled, or start an emulator.
4. Run `flutter run`.

To create an installable Android package, run `flutter build apk --release`.
The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Supabase submission

Create a `classroom_reports` table in Supabase, then build or run the app with:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

The table should contain `id`, `date`, `time`, `campus`, `room`, `answers`,
`item_comments`, `comment`, `inspector`, `created_at`, and `status` columns.
Enable an insert policy for the app in Supabase, and keep PDF/print dependencies
out of the app.

The existing browser preview remains available from the root `index.html`; use
Flutter for the Android app.

The official LDCU logo can replace `assets/images/liceo-logo.png`. Add the
official Vision, Mission, Goal, and Objective wording to
`lib/constants/liceo_info.dart` without paraphrasing it.
