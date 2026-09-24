import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 32: ERROR HANDLING AS AN ARCHITECTURE
// ---------------------------------------------------------------------
// Almost every beginner project handles errors like this:
//
//     try { ... } catch (e) { setState(() => _error = e.toString()); }
//
// and the user sees "DioException [connection timeout]: ...". That is a
// stack trace wearing a UI costume.
//
// The fix is three small layers, each with one job:
//
//   1. FAILURES  — a sealed hierarchy describing WHAT went wrong in terms
//                  your product cares about, not in terms of the HTTP
//                  library you happen to use this year.
//   2. MAPPER    — lives in the DATA layer. Converts DioException /
//                  SocketException / FormatException into a Failure.
//                  This is the ONLY place that knows Dio exists.
//   3. ERROR UI  — one widget that switches on the Failure and renders a
//                  human message, the right icon, and the right action.
//
// Swap Dio for http tomorrow and only the mapper changes.
//
// In a real project these live in core/error/failures.dart,
// core/error/error_mapper.dart and core/widgets/failure_view.dart.
// They are in one file here so the lesson is readable top-to-bottom.
// =====================================================================

// ---------------------------------------------------------------------
// LAYER 1 — THE FAILURE HIERARCHY
// ---------------------------------------------------------------------

/// `sealed` means every subclass is declared in THIS file. That lets the
/// compiler prove a switch is exhaustive — if you add a new failure later,
/// every switch that forgot to handle it becomes a compile error instead of
/// a runtime surprise.
sealed class Failure {
  const Failure();

  /// What the user reads. Never contains a class name or a stack trace.
  String get message;

  /// Whether offering a "Retry" button makes sense. Retrying a 401 is
  /// pointless; retrying a timeout is not.
  bool get isRetryable => true;
}

class NoConnectionFailure extends Failure {
  const NoConnectionFailure();
  @override
  String get message => 'No internet connection. Check your network.';
}

class TimeoutFailure extends Failure {
  const TimeoutFailure();
  @override
  String get message => 'The request took too long. Please try again.';
}

class UnauthorisedFailure extends Failure {
  const UnauthorisedFailure();
  @override
  String get message => 'Your session expired. Please sign in again.';
  @override
  bool get isRetryable => false;
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(this.resource);
  final String resource;
  @override
  String get message => 'We could not find that $resource.';
  @override
  bool get isRetryable => false;
}

class ServerFailure extends Failure {
  const ServerFailure(this.statusCode);
  final int statusCode;
  @override
  String get message => 'Something broke on our side ($statusCode).';
}

/// JSON arrived but did not match the model. Usually a backend contract
/// change — worth logging loudly, but the user can do nothing about it.
class ParsingFailure extends Failure {
  const ParsingFailure();
  @override
  String get message => 'We received unexpected data. We are on it.';
  @override
  bool get isRetryable => false;
}

class UnknownFailure extends Failure {
  const UnknownFailure();
  @override
  String get message => 'Something went wrong. Please try again.';
}

// ---------------------------------------------------------------------
// LAYER 2 — THE MAPPER (data layer)
// ---------------------------------------------------------------------

/// The single choke point where library exceptions become domain failures.
Failure mapExceptionToFailure(Object error) {
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const TimeoutFailure(),
      DioExceptionType.connectionError => const NoConnectionFailure(),
      DioExceptionType.badResponse => _fromStatusCode(
        error.response?.statusCode,
      ),
      // The underlying cause is often more specific than Dio's own type.
      DioExceptionType.unknown when error.error is SocketException =>
        const NoConnectionFailure(),
      _ => const UnknownFailure(),
    };
  }
  if (error is SocketException) return const NoConnectionFailure();
  if (error is TimeoutException) return const TimeoutFailure();
  if (error is FormatException || error is TypeError) {
    return const ParsingFailure();
  }
  return const UnknownFailure();
}

Failure _fromStatusCode(int? code) => switch (code) {
  401 || 403 => const UnauthorisedFailure(),
  404 => const NotFoundFailure('product'),
  final int c when c >= 500 => ServerFailure(c),
  _ => const UnknownFailure(),
};

// ---------------------------------------------------------------------
// RESULT — errors as VALUES instead of control flow
// ---------------------------------------------------------------------

/// Throwing is invisible in a function's signature: `Future<User> getUser()`
/// tells you nothing about what can go wrong. `Future<Result<User>>` forces
/// the caller to acknowledge the failure case.
///
/// Both styles are valid. Use Result when you want the compiler to nag;
/// keep throwing when you use AsyncValue.guard (Day 31), which already turns
/// a throw into typed state.
sealed class Result<T> {
  const Result();

  /// Collapses both branches into one value — the whole point of Result.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success<T>(:final value) => onSuccess(value),
    Error<T>(:final failure) => onFailure(failure),
  };
}

class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}

// ---------------------------------------------------------------------
// A REPOSITORY WRITTEN BOTH WAYS
// ---------------------------------------------------------------------

/// Simulates the exception a real Dio call would throw, so the lesson runs
/// offline and deterministically.
Object _fakeExceptionFor(String scenario) {
  final options = RequestOptions(path: '/products/1');
  return switch (scenario) {
    'timeout' => DioException(
      requestOptions: options,
      type: DioExceptionType.receiveTimeout,
    ),
    'offline' => DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    ),
    '401' => DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 401),
    ),
    '404' => DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 404),
    ),
    '500' => DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 500),
    ),
    'parse' => const FormatException('Unexpected character'),
    _ => StateError('boom'),
  };
}

class ProductRepository {
  /// Style A: return a Result. The signature documents the failure path.
  Future<Result<String>> loadProduct(String scenario) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    try {
      if (scenario == 'success') return const Success('Mechanical Keyboard');
      throw _fakeExceptionFor(scenario);
    } catch (e) {
      // Catch is allowed HERE, at the data boundary, because we immediately
      // convert to a domain type. What is not allowed is catching and
      // returning a String.
      return Error(mapExceptionToFailure(e));
    }
  }
}

// =====================================================================
// LAYER 3 — THE SHARED ERROR UI
// =====================================================================

/// One widget for every failure in the app. Because `Failure` is sealed, the
/// switch below is checked at compile time.
class FailureView extends StatelessWidget {
  const FailureView({
    super.key,
    required this.failure,
    this.onRetry,
    this.onSignIn,
  });

  final Failure failure;
  final VoidCallback? onRetry;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final icon = switch (failure) {
      NoConnectionFailure() => Icons.wifi_off,
      TimeoutFailure() => Icons.hourglass_disabled,
      UnauthorisedFailure() => Icons.lock_outline,
      NotFoundFailure() => Icons.search_off,
      ServerFailure() => Icons.cloud_off,
      ParsingFailure() => Icons.data_object,
      UnknownFailure() => Icons.error_outline,
    };

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 44, color: Colors.redAccent),
        const SizedBox(height: 10),
        Text(
          failure.message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        // The failure itself decides which action is appropriate.
        if (failure is UnauthorisedFailure && onSignIn != null)
          FilledButton.icon(
            onPressed: onSignIn,
            icon: const Icon(Icons.login),
            label: const Text('Sign in'),
          )
        else if (failure.isRetryable && onRetry != null)
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
      ],
    );
  }
}

// =====================================================================
// THE LESSON UI
// =====================================================================

class Day32LessonView extends StatefulWidget {
  const Day32LessonView({super.key});

  @override
  State<Day32LessonView> createState() => _Day32LessonViewState();
}

class _Day32LessonViewState extends State<Day32LessonView> {
  final _repository = ProductRepository();

  String _scenario = 'success';
  bool _loading = false;
  Result<String>? _result;

  Future<void> _run(String scenario) async {
    setState(() {
      _scenario = scenario;
      _loading = true;
      _result = null;
    });
    final result = await _repository.loadProduct(scenario);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.report_problem_outlined, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 32: Error Architecture'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 32 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. Trigger a failure',
            subtitle:
                'Each button throws a different low-level exception. Watch it '
                'become a domain Failure with a sensible message and action.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in [
                      'success',
                      'timeout',
                      'offline',
                      '401',
                      '404',
                      '500',
                      'parse',
                      'weird',
                    ])
                      ChoiceChip(
                        label: Text(s),
                        selected: _scenario == s,
                        onSelected: (_) => _run(s),
                      ),
                  ],
                ),
                const Divider(height: 28),
                SizedBox(height: 170, child: Center(child: _buildResult())),
              ],
            ),
          ),

          _Section(
            title: '2. What actually happened',
            subtitle: 'Exception type → Failure type → message',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Row('Scenario', _scenario),
                _Row(
                  'Raw exception',
                  _scenario == 'success'
                      ? '—'
                      : _fakeExceptionFor(_scenario).runtimeType.toString(),
                ),
                _Row('Mapped failure', switch (_result) {
                  Error(:final failure) => failure.runtimeType.toString(),
                  Success() => 'none',
                  null => '—',
                }),
                _Row('Retryable', switch (_result) {
                  Error(:final failure) => '${failure.isRetryable}',
                  _ => '—',
                }),
              ],
            ),
          ),

          const _Section(
            title: '3. Which style should you use?',
            subtitle: 'Result vs throwing',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Return Result<T> when the caller must consciously handle '
                  'the failure — e.g. a form submit where a validation error '
                  'is a normal outcome, not an exception.',
                ),
                SizedBox(height: 8),
                Text(
                  'Keep throwing when a Riverpod AsyncNotifier consumes it '
                  '(Day 31). AsyncValue.guard already converts a throw into '
                  'AsyncError, so Result would just be a second wrapper. Map '
                  'to a Failure in the repository and throw THAT, then switch '
                  'on it in the error branch.',
                ),
                SizedBox(height: 8),
                Text(
                  'What matters is not which you pick, but that the widget '
                  'layer never sees a DioException.',
                  style: TextStyle(fontWeight: FontWeight.bold),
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
                  Text('• Showing e.toString() to the user.'),
                  Text(
                    '• catch (e) {} with an empty body — the error vanishes '
                    'and you debug a blank screen for an hour.',
                  ),
                  Text(
                    '• Letting DioException reach a widget. The UI should not '
                    'import your HTTP package at all.',
                  ),
                  Text(
                    '• One generic "Error occurred" for every case. Offline '
                    'and expired-session need different actions.',
                  ),
                  Text(
                    '• Offering Retry on a 401 or 404 — it will never work.',
                  ),
                  Text(
                    '• Using a non-sealed base class, which silently lets you '
                    'forget a case in a switch.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    if (_loading) return const CircularProgressIndicator();
    final result = _result;
    if (result == null) return const Text('Pick a scenario above.');

    // fold() removes the need for an `if (isSuccess)` plus two null checks.
    return result.fold(
      onSuccess: (value) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 44, color: Colors.green),
          const SizedBox(height: 10),
          Text('Loaded: $value', style: const TextStyle(fontSize: 15)),
        ],
      ),
      onFailure: (failure) => FailureView(
        failure: failure,
        onRetry: () => _run(_scenario),
        onSignIn: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Would navigate to /login')),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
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
