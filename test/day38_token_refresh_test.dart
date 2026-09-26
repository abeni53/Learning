import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day38_lesson.dart';

// Day 38 — token refresh.
// Run:  flutter test test/day38_token_refresh_test.dart

ResponseBody _json(int status, Map<String, dynamic> body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// Refresh always succeeds, but /profile rejects every token — a server bug
/// or a revoked permission. The client must give up, not loop.
class AlwaysRejectingServer implements HttpClientAdapter {
  int profileCalls = 0;
  int refreshCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    switch (options.uri.path) {
      case '/refresh':
        refreshCalls++;
        return _json(200, {
          'access_token': 'a$refreshCalls',
          'refresh_token': 'r$refreshCalls',
        });
      case '/profile':
        profileCalls++;
        return _json(401, {'error': 'nope'});
      default:
        return _json(404, {});
    }
  }

  @override
  void close({bool force = false}) {}
}

/// /refresh fails with no response at all, as when the device goes offline.
class OfflineRefreshServer implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/refresh') {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return _json(401, {'error': 'token_expired'});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late InMemoryTokenStorage storage;
  late FakeAuthServer server;
  late int sessionExpiredCalls;

  AuthClient makeClient(HttpClientAdapter adapter) => AuthClient(
    storage: storage,
    adapter: adapter,
    onSessionExpired: () => sessionExpiredCalls++,
  );

  setUp(() {
    storage = InMemoryTokenStorage();
    server = FakeAuthServer(latency: Duration.zero);
    sessionExpiredCalls = 0;
  });

  group('attaching tokens', () {
    test('a valid token goes out on every request', () async {
      final client = makeClient(server);
      await client.login();

      expect(await client.profileName(), 'Abenezer');
      expect(server.refreshCalls, 0);
    });

    test('logging out clears both tokens', () async {
      final client = makeClient(server);
      await client.login();

      await client.logout();

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });
  });

  group('refreshing', () {
    test('an expired token is refreshed and the request replayed', () async {
      final client = makeClient(server);
      await client.login();
      server.expireAccessToken();

      final name = await client.profileName();

      expect(name, 'Abenezer');
      expect(server.refreshCalls, 1);
      expect(server.profileCalls, 2, reason: 'original 401, then the replay');
      expect(await storage.readAccessToken(), 'access-v2');
    });

    test('the rotated refresh token is saved, not the old one', () async {
      final client = makeClient(server);
      await client.login();
      server.expireAccessToken();

      await client.profileName();

      expect(await storage.readRefreshToken(), 'refresh-v2');
    });

    test('five simultaneous 401s share a single refresh', () async {
      final client = makeClient(server);
      await client.login();
      server.expireAccessToken();

      final names = await Future.wait([
        for (var i = 0; i < 5; i++) client.profileName(),
      ]);

      expect(names, everyElement('Abenezer'));
      expect(server.refreshCalls, 1);
    });

    test(
      'a request that fails again after refresh is not retried again',
      () async {
        final rejecting = AlwaysRejectingServer();
        await storage.save(accessToken: 'old', refreshToken: 'r0');
        final client = makeClient(rejecting);

        await expectLater(
          client.profileName(),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'status',
              401,
            ),
          ),
        );
        expect(rejecting.refreshCalls, 1);
        expect(
          rejecting.profileCalls,
          2,
          reason: 'original + exactly one retry',
        );
      },
    );
  });

  group('ending the session', () {
    test('a rejected refresh token signs the user out', () async {
      final client = makeClient(server);
      await client.login();
      server
        ..revokeRefreshToken()
        ..expireAccessToken();

      await expectLater(client.profileName(), throwsA(isA<DioException>()));

      expect(sessionExpiredCalls, 1);
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });

    test('a network failure during refresh keeps the session', () async {
      await storage.save(accessToken: 'a1', refreshToken: 'r1');
      final client = makeClient(OfflineRefreshServer());

      await expectLater(client.profileName(), throwsA(isA<DioException>()));

      expect(sessionExpiredCalls, 0);
      expect(await storage.readRefreshToken(), 'r1');
    });

    test('with no session at all, a 401 is passed through untouched', () async {
      final client = makeClient(server);

      await expectLater(client.profileName(), throwsA(isA<DioException>()));

      expect(server.refreshCalls, 0);
      expect(
        sessionExpiredCalls,
        0,
        reason: 'nothing expired; never logged in',
      );
    });
  });

  group('Day38LessonView', () {
    Future<void> tapButton(WidgetTester tester, String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('an expired token is refreshed without the user noticing', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Day38LessonView(storage: storage, server: server),
        ),
      );
      await tester.pumpAndSettle();

      await tapButton(tester, 'Log in');
      await tapButton(tester, 'Expire access token');
      await tapButton(tester, 'Load profile');

      expect(find.text('Abenezer'), findsOneWidget);
      expect(find.text('access-v2'), findsOneWidget);
      expect(find.text('🔑 refreshing access token'), findsOneWidget);
    });

    testWidgets('a revoked session shows the sign-out message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Day38LessonView(storage: storage, server: server),
        ),
      );
      await tester.pumpAndSettle();

      await tapButton(tester, 'Log in');
      await tapButton(tester, 'Revoke session');
      await tapButton(tester, 'Load profile');

      expect(
        find.text('Session expired. Please log in again.'),
        findsOneWidget,
      );
      expect(await storage.readRefreshToken(), isNull);
    });
  });
}
