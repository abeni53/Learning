import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day34_lesson.dart';

// Day 34 — golden (pixel snapshot) tests for AuthStatusView.
//
// Generate or refresh the images:
//   flutter test test/day34_golden_test.dart --update-goldens
// Then run normally; any pixel difference fails the test.
//
// Goldens are OS- and font-sensitive, so these snapshot a single small
// widget at a fixed size rather than a whole screen.

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          // A fixed width keeps the snapshot stable regardless of the default
          // test surface size.
          child: SizedBox(width: 320, child: child),
        ),
      ),
    );
  }

  testWidgets('signed-out state', (tester) async {
    await tester.pumpWidget(wrap(const AuthStatusView(state: AuthInitial())));
    await expectLater(
      find.byType(AuthStatusView),
      matchesGoldenFile('goldens/auth_initial.png'),
    );
  });

  testWidgets('authenticated state', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AuthStatusView(
          state: AuthAuthenticated(AppUser(id: 'u1', email: 'dev@test.com')),
        ),
      ),
    );
    await expectLater(
      find.byType(AuthStatusView),
      matchesGoldenFile('goldens/auth_authenticated.png'),
    );
  });

  testWidgets('failure state', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AuthStatusView(
          state: AuthFailure('Incorrect email or password.'),
        ),
      ),
    );
    await expectLater(
      find.byType(AuthStatusView),
      matchesGoldenFile('goldens/auth_failure.png'),
    );
  });
}
