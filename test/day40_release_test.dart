import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day40_lesson.dart';

// Day 40 — release configuration.
// Run:            flutter test test/day40_release_test.dart
// Against prod:   flutter test test/day40_release_test.dart --dart-define-from-file=config/prod.json

Map<String, dynamic> readConfig(String name) =>
    jsonDecode(File('config/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('config files', () {
    test('dev and prod define exactly the same keys', () {
      expect(readConfig('prod').keys.toSet(), readConfig('dev').keys.toSet());
    });

    test('every key is one AppConfig actually reads', () {
      expect(readConfig('dev').keys.toSet(), {
        'APP_ENV',
        'API_BASE_URL',
        'ENABLE_LOGGING',
      });
    });

    test('prod talks to production over HTTPS with logging off', () {
      final prod = readConfig('prod');
      expect(prod['APP_ENV'], 'prod');
      expect(prod['API_BASE_URL'], startsWith('https://'));
      expect(prod['API_BASE_URL'], isNot(contains('dev')));
      expect(prod['ENABLE_LOGGING'], isFalse);
    });

    test('no config file contains anything that looks like a secret', () {
      // Defines are compiled into the app and can be extracted from it.
      final pattern = RegExp(
        r'secret|password|private|token|api_?key',
        caseSensitive: false,
      );
      for (final name in ['dev', 'prod']) {
        final text = File('config/$name.json').readAsStringSync();
        expect(pattern.hasMatch(text), isFalse, reason: '$name.json');
      }
    });
  });

  group('AppConfig.current', () {
    test('matches whichever environment the test was compiled with', () {
      const config = AppConfig.current;
      final expected = readConfig(config.isProduction ? 'prod' : 'dev');

      expect(config.environment, expected['APP_ENV']);
      expect(config.apiBaseUrl, expected['API_BASE_URL']);
      expect(config.enableLogging, expected['ENABLE_LOGGING']);
    });
  });

  group('build mode', () {
    test('tests run in debug mode with asserts on', () {
      expect(currentBuildMode, BuildMode.debug);
      expect(assertsEnabled, isTrue);
      expect(kReleaseMode, isFalse);
    });
  });

  testWidgets('the lesson shows the injected configuration', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Day40LessonView(
          config: AppConfig(
            environment: 'prod',
            apiBaseUrl: 'https://api.example.com',
            enableLogging: false,
          ),
        ),
      ),
    );

    expect(find.text('prod'), findsOneWidget);
    expect(find.text('https://api.example.com'), findsOneWidget);
    expect(find.text('off'), findsOneWidget);
  });
}
