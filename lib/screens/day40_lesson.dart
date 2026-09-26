import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 40: RELEASE BUILDS & ENVIRONMENTS
// ---------------------------------------------------------------------
// Everything so far ran in DEBUG mode. Shipping means answering:
//
//   • Which mode am I in?        debug / profile / release
//   • Which backend do I talk to? dev / prod  (without editing code)
//   • Is the build signed?        Stores reject debug-signed apps
//   • What version is this?       version: 1.2.0+7 in pubspec.yaml
//   • Can a stack trace be read?  obfuscation + saved debug symbols
//
// This app now reads its environment from compile-time defines:
//   flutter run -d chrome --dart-define-from-file=config/prod.json
//
// Tests: test/day40_release_test.dart
// =====================================================================

/// Values baked in at compile time. `String.fromEnvironment` only works in a
/// const context, so this must stay a const constructor call.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableLogging,
  });

  static const current = AppConfig(
    environment: String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://dev.api.example.com',
    ),
    enableLogging: bool.fromEnvironment('ENABLE_LOGGING', defaultValue: true),
  );

  final String environment;
  final String apiBaseUrl;
  final bool enableLogging;

  bool get isProduction => environment == 'prod';
}

enum BuildMode { debug, profile, release }

BuildMode get currentBuildMode {
  if (kReleaseMode) return BuildMode.release;
  if (kProfileMode) return BuildMode.profile;
  return BuildMode.debug;
}

/// Asserts are removed from profile and release builds, so this is only
/// true in debug. The assignment inside assert() runs only when they are on.
bool get assertsEnabled {
  var enabled = false;
  assert(() {
    enabled = true;
    return true;
  }());
  return enabled;
}

class Day40LessonView extends StatelessWidget {
  const Day40LessonView({super.key, this.config = AppConfig.current});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final mode = currentBuildMode;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.rocket_launch_outlined, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 40: Release Builds'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 40 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. What this build is',
            subtitle: 'Read live from the running app',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Fact(
                  'Build mode',
                  mode.name,
                  highlight: mode == BuildMode.release,
                ),
                _Fact('Asserts enabled', '$assertsEnabled'),
                _Fact(
                  'Environment (APP_ENV)',
                  config.environment,
                  highlight: config.isProduction,
                ),
                _Fact('API base URL', config.apiBaseUrl),
                _Fact('Logging', config.enableLogging ? 'on' : 'off'),
                const SizedBox(height: 10),
                const Text(
                  'Stop the app and relaunch with:\n'
                  'flutter run -d chrome --dart-define-from-file=config/prod.json\n'
                  'and every value above changes — with no code edits.',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),

          const _Section(
            title: '2. Three build modes',
            subtitle: 'Same code, three very different programs',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ModeRow(
                  'debug',
                  'flutter run',
                  'Hot reload, asserts, DevTools, debug banner. Deliberately '
                      'slow and large — never judge performance here.',
                ),
                _ModeRow(
                  'profile',
                  'flutter run --profile',
                  'Release-speed code that DevTools can still inspect. The '
                      'only mode for measuring performance (Day 39).',
                ),
                _ModeRow(
                  'release',
                  'flutter build appbundle',
                  'Fully optimised, asserts stripped, no debugging. What '
                      'users install.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '3. Environments with --dart-define',
            subtitle: 'One codebase, dev and prod backends',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'config/dev.json and config/prod.json hold the values; '
                  'AppConfig reads them at compile time:',
                  style: TextStyle(fontSize: 13),
                ),
                SizedBox(height: 8),
                _Code('''
static const current = AppConfig(
  environment: String.fromEnvironment(
    'APP_ENV', defaultValue: 'dev'),
  apiBaseUrl: String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dev.api.example.com'),
);

// Build for the store against production:
flutter build appbundle \\
  --dart-define-from-file=config/prod.json'''),
                SizedBox(height: 10),
                _Warning(
                  'Defines are compiled INTO the app and can be read back out '
                  'of it. An API URL is fine; an API secret is not. Real '
                  'secrets stay on your server.',
                ),
                SizedBox(height: 10),
                Text(
                  'Need different app IDs, names or icons per environment '
                  '(so dev and prod install side by side)? That is what native '
                  'Android productFlavors and iOS schemes are for, run with '
                  '`flutter run --flavor dev`. Start with dart-define; add '
                  'flavors when you need two apps on one phone.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          const _Section(
            title: '4. Signing for Google Play',
            subtitle:
                'Your android/app/build.gradle.kts still signs release builds '
                'with the debug key. Play rejects that.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Step(
                  '1',
                  'Create an upload keystore (once, keep it forever)',
                  null,
                ),
                _Code('''
keytool -genkey -v -keystore %USERPROFILE%\\upload-keystore.jks ^
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 ^
  -alias upload'''),
                SizedBox(height: 10),
                _Step('2', 'Point to it from android/key.properties', null),
                _Code('''
storePassword=<your password>
keyPassword=<your password>
keyAlias=upload
storeFile=C:/Users/<you>/upload-keystore.jks'''),
                SizedBox(height: 10),
                _Step(
                  '3',
                  'Use it in android/app/build.gradle.kts',
                  'Replace the debug signingConfig in the release build type.',
                ),
                _Code('''
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystoreFile = rootProject.file("key.properties")
if (keystoreFile.exists()) {
    keystoreProperties.load(FileInputStream(keystoreFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}'''),
                SizedBox(height: 10),
                _Warning(
                  'Add key.properties and *.jks to .gitignore BEFORE your next '
                  'commit. Lose the keystore and you may never update your app '
                  'again; leak it and someone else can.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '5. The release checklist',
            subtitle: 'What reviewers and stores actually check',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Check(
                  'Unique application ID',
                  'Yours is still com.example.learning. Play rejects '
                      'com.example.*, and the ID can never change after '
                      'publishing.',
                ),
                _Check(
                  'Version bumped',
                  'pubspec.yaml version: 1.0.0+1 — the part after + is the '
                      'build number and must increase with every upload.',
                ),
                _Check(
                  'App icon',
                  'The flutter_launcher_icons package generates every size '
                      'from one image.',
                ),
                _Check(
                  'App Bundle, not APK',
                  'flutter build appbundle. Play requires .aab; APKs are for '
                      'sideloading and testing.',
                ),
                _Check(
                  'Obfuscation with saved symbols',
                  'flutter build appbundle --obfuscate '
                      '--split-debug-info=build/symbols — keep the symbols or '
                      'crash reports become unreadable.',
                ),
                _Check(
                  'Size checked',
                  'flutter build apk --analyze-size shows what is taking '
                      'space.',
                ),
                _Check(
                  'Tested in release mode',
                  'flutter run --release on a real device. Some bugs only '
                      'appear once asserts and debug checks are gone.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '6. Interview questions',
            subtitle: 'Try answering out loud before you open each one',
            child: Column(
              children: [
                _QA(
                  'What is the difference between debug, profile and release?',
                  'Debug is JIT-compiled for hot reload with asserts and '
                      'debugging on — slow and large. Profile is AOT-compiled '
                      'like release but keeps enough tracing for DevTools, so '
                      'it is the mode for measuring performance. Release is '
                      'fully optimised with asserts stripped.',
                ),
                _QA(
                  'How do you point one app at dev and prod backends?',
                  'Compile-time configuration with --dart-define or '
                      '--dart-define-from-file, read via String.fromEnvironment. '
                      'For separate installs, icons or app IDs, native flavors '
                      '(Android productFlavors, iOS schemes) with --flavor.',
                ),
                _QA(
                  'Can I put API keys in --dart-define?',
                  'Only keys that are safe to be public, like a Maps key '
                      'restricted to your app. Anything in the binary can be '
                      'extracted. Real secrets stay on a server the app calls.',
                ),
                _QA(
                  'What happens if you lose your upload keystore?',
                  'With Play App Signing, Google holds the real app signing '
                      'key, so you can request an upload key reset. Without '
                      'it, you cannot publish updates to that app at all.',
                ),
                _QA(
                  'Why obfuscate, and what is the catch?',
                  'It renames symbols to make reverse engineering harder. The '
                      'catch: stack traces become unreadable unless you keep '
                      'the --split-debug-info output and symbolize crash '
                      'reports with it.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Presentational helpers
// ---------------------------------------------------------------------

class _ModeRow extends StatelessWidget {
  const _ModeRow(this.mode, this.command, this.body);

  final String mode;
  final String command;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(mode, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  command,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: Color(0xFF54C5F8),
                  ),
                ),
              ),
            ],
          ),
          Text(body, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.title, this.body);

  final String number;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            child: Text(number, style: const TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (body != null)
                  Text(body!, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_box_outline_blank,
            size: 18,
            color: Colors.teal,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(body, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.withAlpha(30),
        border: Border.all(color: Colors.orange.withAlpha(140)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber, color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _QA extends StatelessWidget {
  const _QA(this.question, this.answer);

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      title: Text(question, style: const TextStyle(fontSize: 14)),
      children: [Text(answer, style: const TextStyle(fontSize: 13))],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                color: highlight ? Colors.green : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          source,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.45,
            color: Color(0xFFB9E4FF),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
