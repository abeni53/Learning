import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// =====================================================================
// DAY 34: TESTING CUBITS & GOLDEN TESTS
// ---------------------------------------------------------------------
// Day 33 tested a Riverpod AsyncNotifier. Your chat_app uses BLoC, so this
// lesson is the BLoC half of the same skill — and the feature below is
// deliberately shaped like chat_app's AuthCubit so the tests port over.
//
// A Cubit is a pure state machine: input (a method call) -> output (a
// sequence of emitted states). That makes it the easiest thing in Flutter
// to test, because you only ever assert on the ORDER OF STATES.
//
//   bloc_test's `blocTest` = build -> (seed) -> act -> expect -> verify
//
// The second half covers GOLDEN TESTS: instead of asserting "this Text
// exists", you snapshot the rendered pixels and fail if they change. Great
// for design systems, dangerous if you golden every screen.
//
// Tests for this lesson:
//   test/day34_cubit_test.dart     (bloc_test state-sequence tests)
//   test/day34_golden_test.dart    (pixel snapshots)
//
// Run:  flutter test test/day34_cubit_test.dart
//       flutter test test/day34_golden_test.dart --update-goldens
// =====================================================================

// ---------------------------------------------------------------------
// DOMAIN
// ---------------------------------------------------------------------

class AppUser {
  const AppUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

class InvalidCredentials implements Exception {
  const InvalidCredentials();
}

class NetworkDown implements Exception {
  const NetworkDown();
}

abstract class AuthRepository {
  Future<AppUser> signIn({required String email, required String password});
  Future<void> signOut();
}

// ---------------------------------------------------------------------
// STATE
// ---------------------------------------------------------------------

/// A sealed state hierarchy beats a single class with
/// `isLoading`/`user`/`error` fields, because impossible combinations
/// (loading AND error AND a user) simply cannot be represented.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
  @override
  bool operator ==(Object other) => other is AuthInitial;
  @override
  int get hashCode => 0;
}

class AuthLoading extends AuthState {
  const AuthLoading();
  @override
  bool operator ==(Object other) => other is AuthLoading;
  @override
  int get hashCode => 1;
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AppUser user;
  @override
  bool operator ==(Object other) =>
      other is AuthAuthenticated && other.user == user;
  @override
  int get hashCode => user.hashCode;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
  @override
  bool operator ==(Object other) => other is AuthUnauthenticated;
  @override
  int get hashCode => 2;
}

class AuthFailure extends AuthState {
  const AuthFailure(this.message);
  final String message;
  @override
  bool operator ==(Object other) =>
      other is AuthFailure && other.message == message;
  @override
  int get hashCode => message.hashCode;
}

// ---------------------------------------------------------------------
// THE CUBIT — the unit under test
// ---------------------------------------------------------------------

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  Future<void> signIn(String email, String password) async {
    // Validation first: no reason to hit the network for an empty field, and
    // it gives the tests a fast, deterministic branch to assert on.
    if (email.isEmpty || password.isEmpty) {
      emit(const AuthFailure('Email and password are required.'));
      return;
    }

    emit(const AuthLoading());
    try {
      final user = await _repository.signIn(email: email, password: password);
      emit(AuthAuthenticated(user));
    } on InvalidCredentials {
      emit(const AuthFailure('Incorrect email or password.'));
    } on NetworkDown {
      emit(const AuthFailure('You appear to be offline.'));
    } catch (_) {
      emit(const AuthFailure('Something went wrong. Please try again.'));
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    emit(const AuthUnauthenticated());
  }
}

// ---------------------------------------------------------------------
// A FAKE REPOSITORY so the lesson screen runs standalone
// ---------------------------------------------------------------------

class DemoAuthRepository implements AuthRepository {
  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (email == 'offline@test.com') throw const NetworkDown();
    if (password != 'password') throw const InvalidCredentials();
    return AppUser(id: 'u1', email: email);
  }

  @override
  Future<void> signOut() async =>
      Future<void>.delayed(const Duration(milliseconds: 200));
}

// =====================================================================
// THE LESSON UI
// =====================================================================

class Day34LessonView extends StatelessWidget {
  const Day34LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(DemoAuthRepository()),
      child: const _Day34Body(),
    );
  }
}

class _Day34Body extends StatefulWidget {
  const _Day34Body();

  @override
  State<_Day34Body> createState() => _Day34BodyState();
}

class _Day34BodyState extends State<_Day34Body> {
  final _email = TextEditingController(text: 'dev@test.com');
  final _password = TextEditingController(text: 'password');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.verified_user_outlined, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 34: Cubit & Golden Tests'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 34 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. The cubit under test',
            subtitle:
                'password must be "password". Use offline@test.com to force a '
                'network failure.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 12),
                // BlocBuilder rebuilds on every emitted state.
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthStatusView(state: state),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: state is AuthLoading
                                    ? null
                                    : () => context.read<AuthCubit>().signIn(
                                        _email.text,
                                        _password.text,
                                      ),
                                child: const Text('Sign in'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    context.read<AuthCubit>().signOut(),
                                child: const Text('Sign out'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          const _Section(
            title: '2. blocTest — assert on the state sequence',
            subtitle: 'build, act, expect. No pumping, no widgets.',
            child: _Code('''
blocTest<AuthCubit, AuthState>(
  'emits [Loading, Authenticated] on success',
  setUp: () {
    when(() => repo.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => const AppUser(
              id: 'u1', email: 'dev@test.com',
            ));
  },
  build: () => AuthCubit(repo),
  act: (cubit) => cubit.signIn('dev@test.com', 'password'),
  expect: () => const [
    AuthLoading(),
    AuthAuthenticated(AppUser(id: 'u1', email: 'dev@test.com')),
  ],
  verify: (_) {
    verify(() => repo.signIn(
          email: 'dev@test.com',
          password: 'password',
        )).called(1);
  },
);'''),
          ),

          const _Section(
            title: '3. Why states need == ',
            subtitle: 'expect() compares states by equality',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'blocTest compares your expected list against the emitted '
                  'list using ==. Without value equality every state is a new '
                  'object and the test fails with two identical-looking lists.',
                  style: TextStyle(fontSize: 13),
                ),
                SizedBox(height: 8),
                Text(
                  'Hand-written == works, but Equatable (already in chat_app) '
                  'or Freezed (Day 23) removes the boilerplate. Also: a Cubit '
                  'will NOT emit a state equal to the current one, so equality '
                  'affects behaviour, not just tests.',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),

          const _Section(
            title: '4. Golden tests',
            subtitle: 'Snapshot the pixels, diff on every run',
            child: _Code('''
testWidgets('error state matches golden', (tester) async {
  await tester.pumpWidget(wrap(
    const AuthStatusView(
      state: AuthFailure('Incorrect email or password.'),
    ),
  ));

  await expectLater(
    find.byType(AuthStatusView),
    matchesGoldenFile('goldens/auth_error.png'),
  );
});

// First run:  flutter test --update-goldens
// After that: any pixel change fails the test.'''),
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
                    '• States without == — blocTest fails and the diff looks '
                    'identical.',
                  ),
                  Text(
                    '• Expecting the initial state in expect(). blocTest only '
                    'records what is emitted AFTER act.',
                  ),
                  Text('• Forgetting `wait:` for debounced or delayed cubits.'),
                  Text(
                    '• Goldening a screen containing a timestamp, animation or '
                    'network image — it will flake forever.',
                  ),
                  Text(
                    '• Committing goldens generated on another OS. Fonts differ, '
                    'so CI fails. Golden small widgets, not whole screens.',
                  ),
                  Text(
                    '• Blindly running --update-goldens when a test fails. That '
                    'is how a real regression gets approved.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulled out as its own widget so the golden test can snapshot exactly this
/// and nothing else — small, deterministic surface.
class AuthStatusView extends StatelessWidget {
  const AuthStatusView({super.key, required this.state});

  final AuthState state;

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) = switch (state) {
      AuthInitial() => (Icons.lock_outline, 'Signed out.', Colors.grey),
      AuthLoading() => (Icons.hourglass_top, 'Signing in…', Colors.blue),
      AuthAuthenticated(:final user) => (
        Icons.check_circle,
        'Signed in as ${user.email}',
        Colors.green,
      ),
      AuthUnauthenticated() => (Icons.logout, 'Signed out.', Colors.grey),
      AuthFailure(:final message) => (
        Icons.error_outline,
        message,
        Colors.redAccent,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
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
