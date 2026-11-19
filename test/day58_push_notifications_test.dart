import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day58_lesson.dart';

void main() {
  group('Day 58: Push Notifications & FCM Architecture Tests', () {
    testWidgets('renders Day 58 title, device token and payload options', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day58LessonView(),
        ),
      );

      expect(find.text('Day 58: Push Notifications & FCM'), findsOneWidget);
      expect(find.text('Push Notification Lifecycle'), findsOneWidget);
      expect(find.text('FCM / APNs Device Registration Token'), findsOneWidget);
      expect(find.textContaining('fcm_tok_8f9a2b7c4d1e'), findsOneWidget);
      expect(find.text('📦 Order Out for Delivery!'), findsOneWidget);
      expect(find.text('🏷️ Flash Sale Price Drop'), findsOneWidget);
      expect(find.text('⚡ Silent Cache Refresh'), findsOneWidget);
    });

    testWidgets('copy token button triggers confirmation', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day58LessonView(),
        ),
      );

      final copyBtn = find.byKey(const Key('copy_token_button'));
      await tester.tap(copyBtn);
      await tester.pump();

      expect(find.text('Device token copied to clipboard!'), findsOneWidget);
    });

    testWidgets('dispatching foreground notification displays in-app banner and deep-links on tap', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day58LessonView(),
        ),
      );

      // Default is Foreground + Order Shipped template
      final dispatchBtn = find.byKey(const Key('dispatch_push_button'));
      await tester.tap(dispatchBtn);
      await tester.pump();

      expect(find.text('In-App Foreground Heads-Up Banner'), findsOneWidget);
      expect(find.text('Tap to View In-App'), findsOneWidget);

      final tapAction = find.byKey(const Key('tap_notification_action'));
      await tester.tap(tapAction);
      await tester.pump();

      expect(find.textContaining('Routed via GoRouter: Navigated to "/orders/9842"'), findsOneWidget);
      // Banner is dismissed after tap
      expect(find.text('In-App Foreground Heads-Up Banner'), findsNothing);
    });

    testWidgets('silent push template executes without displaying banner', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day58LessonView(),
        ),
      );

      // Select silent template
      final silentCard = find.byKey(const Key('template_card_silent_sync'));
      await tester.tap(silentCard);
      await tester.pump();

      final dispatchBtn = find.byKey(const Key('dispatch_push_button'));
      await tester.tap(dispatchBtn);
      await tester.pump();

      expect(find.textContaining('Silent background sync executed. No UI banner shown.'), findsOneWidget);
      expect(find.text('In-App Foreground Heads-Up Banner'), findsNothing);
    });

    testWidgets('background app state displays system tray notification and routes on tap', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day58LessonView(),
        ),
      );

      // Select Background mode
      await tester.tap(find.text('Background'));
      await tester.pump();

      expect(find.textContaining('Background: App minimized. OS renders system banner.'), findsOneWidget);

      // Dispatch notification
      final dispatchBtn = find.byKey(const Key('dispatch_push_button'));
      await tester.tap(dispatchBtn);
      await tester.pump();

      expect(find.text('System Notification Tray (Simulated Lock Screen)'), findsOneWidget);
      expect(find.text('Tap System Notification (Triggers Deep Link)'), findsOneWidget);

      final tapAction = find.byKey(const Key('tap_notification_action'));
      await tester.tap(tapAction);
      await tester.pump();

      expect(find.textContaining('Routed via GoRouter: Navigated to "/orders/9842"'), findsOneWidget);
    });
  });
}
