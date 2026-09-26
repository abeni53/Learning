import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// =====================================================================
// DAY 38: SECURE TOKEN STORAGE & AUTOMATIC REFRESH
// ---------------------------------------------------------------------
// Real login APIs hand you two tokens:
//
//   access token   short-lived (minutes). Sent on every request.
//   refresh token  long-lived (days). Only used to get a new access token.
//
// When the access token expires the server answers 401. The user should
// never notice: an interceptor catches the 401, swaps the refresh token
// for a new pair, and replays the original request.
//
// Three things make this hard to get right:
//   1. Five requests fail at once -> exactly ONE refresh, not five.
//   2. The refresh request itself must not go through the same interceptor,
//      or a failed refresh triggers another refresh, forever.
//   3. A retried request that fails again must not retry again.
//
// The server below is fake but the Dio pipeline is real: the adapter
// replaces only the network, so every interceptor runs as in production.
//
// Tests: test/day38_token_refresh_test.dart
// =====================================================================

// ---------------------------------------------------------------------
// STORAGE
// ---------------------------------------------------------------------

abstract class TokenStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clear();
}

/// Keychain on iOS/macOS, encrypted storage on Android, the credential
/// store on Windows/Linux. On web it is experimental: the data sits in
/// localStorage, encrypted with a key the browser also holds.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessKey = 'day38_access_token';
  static const _refreshKey = 'day38_refresh_token';

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

class InMemoryTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> clear() async => _access = _refresh = null;
}

// ---------------------------------------------------------------------
// FAKE SERVER (replaces the network, not the Dio pipeline)
// ---------------------------------------------------------------------

class FakeAuthServer implements HttpClientAdapter {
  FakeAuthServer({this.latency = const Duration(milliseconds: 400)});

  final Duration latency;

  int _version = 0;
  String? _validAccess;
  String? _validRefresh;

  int refreshCalls = 0;
  int profileCalls = 0;

  /// Simulates the access token's short lifetime running out.
  void expireAccessToken() => _validAccess = null;

  /// Simulates "signed out on another device" or an admin revoking access.
  void revokeRefreshToken() => _validRefresh = null;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(latency);

    switch (options.uri.path) {
      case '/login':
        return _json(200, _issueTokens());

      case '/refresh':
        final sent = (options.data as Map?)?['refresh_token'];
        if (sent == null || sent != _validRefresh) {
          return _json(401, {'error': 'invalid_refresh_token'});
        }
        refreshCalls++;
        // Rotation: the old refresh token stops working once used.
        return _json(200, _issueTokens());

      case '/profile':
        profileCalls++;
        final header = options.headers['Authorization'];
        if (_validAccess == null || header != 'Bearer $_validAccess') {
          return _json(401, {'error': 'token_expired'});
        }
        return _json(200, {'name': 'Abenezer', 'plan': 'Pro'});

      default:
        return _json(404, {'error': 'not_found'});
    }
  }

  Map<String, dynamic> _issueTokens() {
    _version++;
    _validAccess = 'access-v$_version';
    _validRefresh = 'refresh-v$_version';
    return {'access_token': _validAccess, 'refresh_token': _validRefresh};
  }

  ResponseBody _json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

// ---------------------------------------------------------------------
// THE INTERCEPTOR
// ---------------------------------------------------------------------

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.storage,
    this.onSessionExpired,
    this.log,
  });

  /// The client this interceptor is attached to, used to replay requests.
  final Dio dio;

  /// A separate client WITHOUT this interceptor. If refresh went through
  /// `dio`, a 401 from /refresh would trigger another refresh, forever.
  final Dio refreshDio;

  final TokenStorage storage;
  final void Function()? onSessionExpired;
  final void Function(String)? log;

  /// The refresh in progress, shared by every request that hits a 401 while
  /// it runs. This is what turns five 401s into one refresh.
  Future<bool>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.readAccessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final alreadyRetried = request.extra['retried'] == true;

    if (err.response?.statusCode != 401 || alreadyRetried) {
      return handler.next(err);
    }

    // Another request may have refreshed while this one was in flight with
    // the old token. If so, skip refreshing and just replay.
    final sentWith = request.headers['Authorization'];
    final current = await storage.readAccessToken();
    final alreadyFresh = current != null && sentWith != 'Bearer $current';

    if (!alreadyFresh) {
      final refreshed = await (_refreshing ??= _refresh().whenComplete(
        () => _refreshing = null,
      ));
      if (!refreshed) return handler.next(err);
    }

    log?.call('↻ retrying ${request.path}');
    try {
      final response = await dio.fetch<dynamic>(
        request.copyWith(extra: {...request.extra, 'retried': true}),
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<bool> _refresh() async {
    final refreshToken = await storage.readRefreshToken();
    // Never logged in: nothing to refresh, and no session to "expire".
    if (refreshToken == null) return false;

    log?.call('🔑 refreshing access token');
    try {
      final response = await refreshDio.post<Map<String, dynamic>>(
        '/refresh',
        data: {'refresh_token': refreshToken},
      );
      final body = response.data!;
      await storage.save(
        accessToken: body['access_token'] as String,
        refreshToken: body['refresh_token'] as String,
      );
      log?.call('✓ new token saved');
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        // The server rejected the refresh token: the session is truly over.
        log?.call('✗ refresh rejected — signing out');
        await storage.clear();
        onSessionExpired?.call();
      } else {
        // Offline or a server hiccup. Keep the tokens: logging the user out
        // because the Wi-Fi dropped would be infuriating.
        log?.call('✗ refresh failed (network) — keeping session');
      }
      return false;
    }
  }
}

class _LogInterceptor extends Interceptor {
  _LogInterceptor(this.log);

  final void Function(String) log;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final retry = options.extra['retried'] == true ? ' (retry)' : '';
    log('→ ${options.method} ${options.path}$retry');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log('← ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log('← ${err.response?.statusCode ?? 'ERR'} ${err.requestOptions.path}');
    handler.next(err);
  }
}

// ---------------------------------------------------------------------
// CLIENT
// ---------------------------------------------------------------------

class AuthClient {
  AuthClient({
    required this.storage,
    required HttpClientAdapter adapter,
    void Function()? onSessionExpired,
    void Function(String)? log,
  }) {
    final options = BaseOptions(baseUrl: 'https://api.example.test');
    refreshDio = Dio(options)..httpClientAdapter = adapter;
    dio = Dio(options)..httpClientAdapter = adapter;
    if (log != null) dio.interceptors.add(_LogInterceptor(log));
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storage: storage,
        onSessionExpired: onSessionExpired,
        log: log,
      ),
    );
  }

  final TokenStorage storage;
  late final Dio dio;
  late final Dio refreshDio;

  Future<void> login() async {
    // Uses refreshDio: a failed login is a 401 that must NOT trigger refresh.
    final response = await refreshDio.post<Map<String, dynamic>>('/login');
    final body = response.data!;
    await storage.save(
      accessToken: body['access_token'] as String,
      refreshToken: body['refresh_token'] as String,
    );
  }

  Future<String> profileName() async {
    final response = await dio.get<Map<String, dynamic>>('/profile');
    return response.data!['name'] as String;
  }

  Future<void> logout() => storage.clear();
}

// =====================================================================
// THE LESSON UI
// =====================================================================

class Day38LessonView extends StatefulWidget {
  const Day38LessonView({super.key, this.storage, this.server});

  /// Injected by tests; the app uses real secure storage.
  final TokenStorage? storage;
  final FakeAuthServer? server;

  @override
  State<Day38LessonView> createState() => _Day38LessonViewState();
}

class _Day38LessonViewState extends State<Day38LessonView> {
  late final FakeAuthServer _server = widget.server ?? FakeAuthServer();
  late final AuthClient _client;

  final List<String> _log = [];
  String? _accessToken;
  String? _refreshToken;
  String? _profile;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _client = AuthClient(
      storage: widget.storage ?? SecureTokenStorage(),
      adapter: _server,
      log: _addLog,
      onSessionExpired: _onSessionExpired,
    );
    // Tokens from a previous run, if any. The fake server restarted, so
    // they are no longer valid — exactly like a real expired session.
    _readTokens();
  }

  void _addLog(String line) {
    if (!mounted) return;
    setState(() => _log.insert(0, line));
  }

  void _onSessionExpired() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session expired. Please log in again.')),
    );
  }

  Future<void> _readTokens() async {
    final access = await _client.storage.readAccessToken();
    final refresh = await _client.storage.readRefreshToken();
    if (!mounted) return;
    setState(() {
      _accessToken = access;
      _refreshToken = refresh;
    });
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    setState(() => _busy = true);
    _addLog('── $label');
    try {
      await action();
    } on DioException catch (e) {
      _addLog('✗ request failed (${e.response?.statusCode ?? 'network'})');
      if (mounted) setState(() => _profile = null);
    } finally {
      await _readTokens();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadProfile() async {
    final name = await _client.profileName();
    if (mounted) setState(() => _profile = name);
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = _refreshToken != null;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.key, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 38: Tokens & Refresh'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 38 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. Try it',
            subtitle:
                'Log in, expire the access token, then load the profile. '
                'Watch the log: the 401 is repaired without you noticing.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Fact('Signed in', loggedIn ? 'yes' : 'no', ok: loggedIn),
                _Fact('Access token', _accessToken ?? '—'),
                _Fact('Refresh token', _refreshToken ?? '—'),
                _Fact('Profile', _profile ?? '—'),
                _Fact('Refresh calls on server', '${_server.refreshCalls}'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _run('log in', _client.login),
                      child: const Text('Log in'),
                    ),
                    FilledButton.tonal(
                      onPressed: _busy
                          ? null
                          : () => _run('load profile', _loadProfile),
                      child: const Text('Load profile'),
                    ),
                    FilledButton.tonal(
                      onPressed: _busy
                          ? null
                          : () => _run('3 requests at once', () async {
                              await Future.wait([
                                _loadProfile(),
                                _loadProfile(),
                                _loadProfile(),
                              ]);
                            }),
                      child: const Text('3 requests at once'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        _server.expireAccessToken();
                        _addLog('⏰ server: access token expired');
                      },
                      icon: const Icon(Icons.timer_off_outlined, size: 18),
                      label: const Text('Expire access token'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        _server.revokeRefreshToken();
                        _server.expireAccessToken();
                        _addLog('⛔ server: session revoked');
                      },
                      icon: const Icon(Icons.block, size: 18),
                      label: const Text('Revoke session'),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _run('log out', _client.logout),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          _Section(
            title: '2. Network log',
            subtitle: 'Newest first',
            child: Container(
              height: 220,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(120),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _log.isEmpty
                  ? const Text(
                      'Nothing yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  : ListView(
                      children: [
                        for (final line in _log)
                          Text(
                            line,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              height: 1.5,
                              color: Color(0xFFB9E4FF),
                            ),
                          ),
                      ],
                    ),
            ),
          ),

          const _Section(
            title: '3. The heart of the interceptor',
            subtitle: 'Share one refresh between every request that needs it',
            child: _Code('''
Future<bool>? _refreshing;

onError(err, handler) async {
  if (err.response?.statusCode != 401 ||
      err.requestOptions.extra['retried'] == true) {
    return handler.next(err);          // not ours, or already retried
  }

  // Join the refresh already running, or start one.
  final ok = await (_refreshing ??=
      _refresh().whenComplete(() => _refreshing = null));
  if (!ok) return handler.next(err);

  // Replay once, flagged so it can never loop.
  handler.resolve(await dio.fetch(
    err.requestOptions.copyWith(extra: {'retried': true}),
  ));
}'''),
          ),

          const _Section(
            title: '4. Where do tokens belong?',
            subtitle: 'Anything that can act as the user is a secret',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StorageRow(
                  'SharedPreferences / Hive',
                  'Plain files. Readable on a rooted phone and included in '
                      'unencrypted backups. Fine for a theme; never for tokens.',
                  ok: false,
                ),
                _StorageRow(
                  'flutter_secure_storage',
                  'Keychain / Keystore-backed on mobile. The right home for '
                      'refresh tokens. On web it is experimental and much '
                      'weaker.',
                  ok: true,
                ),
                _StorageRow(
                  'Memory only',
                  'Safest for access tokens, since they are short-lived '
                      'anyway — but lost on restart, forcing a refresh.',
                  ok: true,
                ),
                SizedBox(height: 4),
                Text(
                  'On web, the usual advice is to let the server keep the '
                  'refresh token in an HttpOnly cookie that JavaScript cannot '
                  'read at all.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          const _Section(
            title: '5. Interview questions',
            subtitle: 'Try answering out loud before you open each one',
            child: Column(
              children: [
                _QA(
                  'How do you refresh an expired access token automatically?',
                  'An interceptor catches 401 responses, exchanges the refresh '
                      'token for a new pair, saves it, and replays the '
                      'original request. The refresh call goes through a '
                      'separate client without that interceptor, and replayed '
                      'requests are flagged so they are retried only once.',
                ),
                _QA(
                  'Several requests get a 401 at the same time. What happens?',
                  'They must share one refresh. The first starts it and stores '
                      'the Future; the others await that same Future, then '
                      'all replay with the new token. Dio\'s QueuedInterceptor '
                      'is another way to get there, by handling errors one at '
                      'a time.',
                ),
                _QA(
                  'When should the app log the user out?',
                  'Only when the server rejects the refresh token (401/403). '
                      'A timeout or no connection during refresh should keep '
                      'the session so the user can retry once they are back '
                      'online.',
                ),
                _QA(
                  'Where do you store tokens in Flutter?',
                  'Refresh tokens in flutter_secure_storage, which uses the '
                      'Keychain on iOS and Keystore-backed encryption on '
                      'Android. Never SharedPreferences. Access tokens can '
                      'live in memory. Clear everything on logout.',
                ),
                _QA(
                  'What is refresh token rotation?',
                  'Each refresh returns a NEW refresh token and invalidates the '
                      'old one. If a stolen token is used, the real user\'s '
                      'next refresh fails and the server can detect the theft '
                      'and revoke the session.',
                ),
              ],
            ),
          ),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Common mistakes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Sending /refresh through the same interceptor — an '
                    'endless refresh loop when it fails.',
                  ),
                  Text(
                    '• No "retried" flag, so a request that is rejected again '
                    'retries forever.',
                  ),
                  Text(
                    '• Refreshing once per failed request, which with rotation '
                    'invalidates the tokens the other refreshes just received.',
                  ),
                  Text(
                    '• Logging the user out when the refresh merely timed out.',
                  ),
                  Text(
                    '• Storing tokens in SharedPreferences, or printing them in '
                    'logs and crash reports.',
                  ),
                  Text('• Forgetting to clear tokens on logout.'),
                ],
              ),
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

class _StorageRow extends StatelessWidget {
  const _StorageRow(this.name, this.body, {required this.ok});

  final String name;
  final String body;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 18,
            color: ok ? Colors.green : Colors.redAccent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(body, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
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
  const _Fact(this.label, this.value, {this.ok});

  final String label;
  final String value;
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    final color = switch (ok) {
      true => Colors.green,
      false => Colors.redAccent,
      null => null,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              color: color,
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
