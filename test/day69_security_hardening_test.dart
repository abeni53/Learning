import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day69_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day69LessonView());

  group('Day 69 · Security Hardening', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 69 · Security Hardening'), findsOneWidget);
      expect(find.textContaining('Mobile App Security Essentials'),
          findsOneWidget);
    });

    testWidgets('certificate pinning blocks MITM proxy when enabled',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.textContaining('TLS Handshake Verified'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cert_rogue')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Handshake Aborted'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pinning_switch')));
      await tester.pumpAndSettle();
      expect(find.textContaining('UNPINNED'), findsOneWidget);
    });

    testWidgets('security audit checklist updates percentage', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('0%'), findsOneWidget);

      await tester.tap(
        find.text('Release built with --obfuscate --split-debug-info'),
      );
      await tester.pumpAndSettle();

      expect(find.text('20%'), findsOneWidget);
    });

    testWidgets('obfuscation build recipe renders', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.textContaining('Obfuscated Release Build Command'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.textContaining('--obfuscate'), findsWidgets);
    });
  });
}
