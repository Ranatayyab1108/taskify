# Taskify

Offline daily task planner built with Flutter.
**SQLite** (sqflite) for storage, **Provider** for state, **local notifications** for reminders.

Runs on **Android only** (emulator or real phone). SQLite via `sqflite` does not work in Chrome/Web.

---

## 1. Install the tools (one time)

| Tool | Purpose |
|---|---|
| **Flutter SDK** | https://docs.flutter.dev/install - add `flutter/bin` to your PATH |
| **Android Studio** | Installs the Android SDK + emulator (you only use it for setup) |
| **VS Code** | Your editor |
| VS Code extensions **Flutter** and **Dart** | Search "Flutter" in the Extensions tab (installing Flutter also installs Dart) |

Then in a terminal:

```
flutter doctor
flutter doctor --android-licenses
```

Run `flutter doctor` until the **Flutter**, **Android toolchain** and **VS Code** lines have green ticks.
(Chrome / Visual Studio / Xcode warnings can be ignored.)

## 2. Get a device

**Emulator:** Android Studio -> More Actions -> Virtual Device Manager -> Create Device
(Pixel + a recent system image, e.g. API 34/35) -> press the Play button.

**Real phone:** Settings -> About phone -> tap *Build number* 7 times -> Developer options ->
turn on **USB debugging** -> plug in via USB and accept the prompt on the phone.

Check that Flutter sees it:
```
flutter devices
```

## 3. Set up the project (one command)

Unzip this project, open the folder in VS Code (**File -> Open Folder**), open the terminal
(**Terminal -> New Terminal**) and run:

```
dart tool/setup.dart
```

This automatically:
1. creates the `android/` folder (`flutter create`),
2. enables core library desugaring in `android/app/build.gradle(.kts)`,
3. adds notification permissions and receivers to `AndroidManifest.xml`,
4. names the app "Taskify",
5. runs `flutter pub get`.

It is safe to run again if something goes wrong. The first run needs internet (downloads packages);
the finished app itself is fully offline and has no INTERNET permission.

## 4. Run

1. Start the emulator, or plug in the phone.
2. In VS Code pick the device in the **bottom-right corner** of the window.
3. Press **F5** (Run -> Start Debugging), or in the terminal:

```
flutter run
```

The first build takes a few minutes (Gradle downloads things). Later builds are fast.
While running: `r` = hot reload, `R` = hot restart, `q` = quit.

## 5. Run the tests

```
flutter test
```

---

## Using the app

- **Tasks** tab: list, filter by category, sort, tick a task to complete it, **Add task** button.
- **Search** tab: search by title + category filter + sort.
- **Done** tab: completed tasks (tap the tick to move one back to pending).
- **Settings** tab: reminders on/off, default reminder, default category, clear completed.
- Sample tasks are inserted on the first launch only.

**Testing a reminder:** add a task due 3-4 minutes from now with *At due time*
(or *15 minutes before* and a due time ~16 minutes away), then press Home on the device and wait.
On Android 13+ allow the notification permission when asked. For on-time delivery, open
Settings -> *Exact reminder timing* and allow "Alarms & reminders".

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter` / `dart` not recognised | Flutter's `bin` folder is not on PATH. Restart VS Code after adding it. |
| `flutter doctor` shows Android license issue | `flutter doctor --android-licenses`, press `y` to everything |
| No device in VS Code's bottom-right | Start the emulator first, or check `flutter devices` / USB debugging |
| Build error: `requires core library desugaring` | Run `dart tool/setup.dart` again |
| Gradle / "Could not resolve" errors | Check your internet, then `flutter clean` and `flutter run` |
| `MissingPluginException` after adding packages | Stop the app fully and run again (hot reload is not enough) |
| App crashes on Chrome / Windows | Expected - choose an Android device |
| Reminder arrives late | Allow "Alarms & reminders" (see above); some phones also need battery optimisation turned off for the app |
| Want a fresh database | Uninstall the app from the device, run again |

---

## Manual setup (only if `tool/setup.dart` fails)

```
flutter create --platforms=android --project-name flutter_application_1 .
```
Delete the generated `test/widget_test.dart` if it exists, then:

**`android/app/build.gradle.kts`** - inside `android { compileOptions { ... } }` add
```kotlin
isCoreLibraryDesugaringEnabled = true
```
and at the bottom of the file add
```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```
(Groovy `build.gradle`: `coreLibraryDesugaringEnabled true` and `coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`.)

**`android/app/src/main/AndroidManifest.xml`** - above `<application>`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
```
and inside `<application>`, after the `<activity>`:
```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```
Then `flutter pub get` and `flutter run`.

---

## Project structure

```
lib/
  main.dart                     app start, providers
  routes.dart                   named routes
  models/task.dart              Task, categories, reminder options
  data/task_database.dart       SQLite + sample data
  providers/                    TaskProvider, SettingsProvider
  services/notification_service.dart   local reminders
  screens/                      home, add/edit, detail, search, completed, settings, tab shell
  widgets/                      reusable UI pieces
  theme/app_theme.dart          colours, spacing, theme
  utils/format.dart             date/time formatting
test/                           model, filter and widget tests
tool/setup.dart                 one-time setup script
```

The package name must stay `flutter_application_1` because the tests import it.
