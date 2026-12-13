// One-time project setup for Taskify.
//
// Run from the project folder:   dart tool/setup.dart
//
// What it does (safe to run more than once):
//   1. Generates the android/ platform folder with `flutter create`.
//   2. Removes the default counter-app test that flutter create adds.
//   3. Enables core library desugaring in android/app/build.gradle(.kts).
//   4. Adds notification permissions + receivers to AndroidManifest.xml.
//   5. Sets the launcher name to "Taskify".
//   6. Runs `flutter pub get`.
import 'dart:io';

const _desugarLib = 'com.android.tools:desugar_jdk_libs:2.1.4';

const _permissions = '''
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>

''';

const _receivers = '''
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
''';

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    _fail('pubspec.yaml not found. Run this from the project folder '
        '(the one that contains pubspec.yaml).');
  }

  // 1. Platform folder
  if (!Directory('android').existsSync()) {
    _step('Creating the android/ folder (flutter create)');
    final code = await _run('flutter', [
      'create',
      '--platforms=android',
      '--project-name',
      'flutter_application_1',
      '--org',
      'com.example',
      '.',
    ]);
    if (code != 0) {
      _fail('flutter create failed. Run "flutter doctor" and fix any problems first.');
    }
  } else {
    _step('android/ folder already exists - skipping flutter create');
  }

  // 2. Default counter-app test would not compile against Taskify
  final defaultTest = File('test/widget_test.dart');
  if (defaultTest.existsSync() && defaultTest.readAsStringSync().contains('MyApp')) {
    defaultTest.deleteSync();
    _step('Removed default test/widget_test.dart');
  }

  _patchGradle();
  _patchManifest();

  // 6. Dependencies
  _step('Fetching packages (flutter pub get)');
  final code = await _run('flutter', ['pub', 'get']);
  if (code != 0) _fail('flutter pub get failed. Check your internet connection and try again.');

  stdout.writeln('\nSetup complete. Start an emulator or plug in a phone, then run:');
  stdout.writeln('  flutter run');
}

void _patchGradle() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final isKotlin = kts.existsSync();
  final file = isKotlin ? kts : groovy;
  if (!file.existsSync()) {
    _fail('Could not find android/app/build.gradle(.kts). Follow README "Manual setup".');
  }

  var text = file.readAsStringSync();
  if (text.contains('coreLibraryDesugaring')) {
    _step('Gradle already patched - skipping');
    return;
  }

  final enableLine = isKotlin
      ? 'isCoreLibraryDesugaringEnabled = true'
      : 'coreLibraryDesugaringEnabled true';
  final depLine = isKotlin
      ? 'coreLibraryDesugaring("$_desugarLib")'
      : "coreLibraryDesugaring '$_desugarLib'";

  final compileOptions = RegExp(r'compileOptions\s*\{');
  if (!compileOptions.hasMatch(text)) {
    _fail('compileOptions block not found in ${file.path}. Follow README "Manual setup".');
  }
  text = text.replaceFirstMapped(
    compileOptions,
    (m) => '${m[0]}\n        $enableLine',
  );

  final depsBlock = RegExp(r'^dependencies\s*\{', multiLine: true);
  if (depsBlock.hasMatch(text)) {
    text = text.replaceFirstMapped(depsBlock, (m) => '${m[0]}\n    $depLine');
  } else {
    text = '${text.trimRight()}\n\ndependencies {\n    $depLine\n}\n';
  }

  file.writeAsStringSync(text);
  _step('Patched ${file.path} (core library desugaring)');
}

void _patchManifest() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    _fail('AndroidManifest.xml not found. Follow README "Manual setup".');
  }
  var text = file.readAsStringSync();
  var changed = false;

  if (!text.contains('POST_NOTIFICATIONS')) {
    final app = RegExp(r'[ \t]*<application');
    if (!app.hasMatch(text)) _fail('<application> tag not found in AndroidManifest.xml.');
    text = text.replaceFirstMapped(app, (m) => '$_permissions${m[0]}');
    changed = true;
  }

  if (!text.contains('ScheduledNotificationReceiver')) {
    final close = RegExp(r'[ \t]*</application>');
    if (!close.hasMatch(text)) _fail('</application> tag not found in AndroidManifest.xml.');
    text = text.replaceFirstMapped(close, (m) => '$_receivers${m[0]}');
    changed = true;
  }

  if (text.contains('android:label="flutter_application_1"')) {
    text = text.replaceFirst('android:label="flutter_application_1"', 'android:label="Taskify"');
    changed = true;
  }

  if (changed) {
    file.writeAsStringSync(text);
    _step('Patched AndroidManifest.xml (permissions, receivers, app name)');
  } else {
    _step('AndroidManifest.xml already patched - skipping');
  }
}

Future<int> _run(String cmd, List<String> args) async {
  final p = await Process.start(
    cmd,
    args,
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  return p.exitCode;
}

void _step(String msg) => stdout.writeln('==> $msg');

Never _fail(String msg) {
  stderr.writeln('\nERROR: $msg');
  exit(1);
}
