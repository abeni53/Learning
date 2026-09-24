import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day34_lesson.dart';
import 'package:mocktail/mocktail.dart';

// Day 34 — state-sequence tests for AuthCubit.
// Run:  flutter test test/day34_cubit_test.dart

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;

  const user = AppUser(id: 'u1', email: 'dev@test.com');

  setUp(() {
    repository = MockAuthRepository();
  });

  void stubSignIn(Future<AppUser> Function() answer) {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => answer());
  }

  group('AuthCubit.signIn', () {
    test('starts in AuthInitial', () {
      expect(AuthCubit(repository).state, const AuthInitial());
    });

    blocTest<AuthCubit, AuthState>(
      'emits [Loading, Authenticated] on success',
      setUp: () => stubSignIn(() async => user),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn('dev@test.com', 'password'),
      // Note the initial state is NOT listed — blocTest only records states
      // emitted after `act`.
      expect: () => const [AuthLoading(), AuthAuthenticated(user)],
      verify: (_) {
        verify(
          () => repository.signIn(email: 'dev@test.com', password: 'password'),
        ).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'emits [Loading, Failure] when credentials are wrong',
      setUp: () => stubSignIn(() => Future.error(const InvalidCredentials())),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn('dev@test.com', 'wrong'),
      expect: () => const [
        AuthLoading(),
        AuthFailure('Incorrect email or password.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits [Loading, Failure] with an offline message when the network is down',
      setUp: () => stubSignIn(() => Future.error(const NetworkDown())),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn('dev@test.com', 'password'),
      expect: () => const [
        AuthLoading(),
        AuthFailure('You appear to be offline.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'maps an unexpected error to a generic message',
      setUp: () => stubSignIn(() => Future.error(StateError('boom'))),
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn('dev@test.com', 'password'),
      expect: () => const [
        AuthLoading(),
        AuthFailure('Something went wrong. Please try again.'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'skips the network entirely when a field is empty',
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signIn('', 'password'),
      // No AuthLoading — validation short-circuits before the request.
      expect: () => const [AuthFailure('Email and password are required.')],
      verify: (_) {
        verifyNever(
          () => repository.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        );
      },
    );
  });

  group('AuthCubit.signOut', () {
    blocTest<AuthCubit, AuthState>(
      'emits [Unauthenticated] and calls the repository',
      setUp: () {
        when(() => repository.signOut()).thenAnswer((_) async {});
      },
      build: () => AuthCubit(repository),
      // seed puts the cubit into a starting state without running signIn.
      seed: () => const AuthAuthenticated(user),
      act: (cubit) => cubit.signOut(),
      expect: () => const [AuthUnauthenticated()],
      verify: (_) => verify(() => repository.signOut()).called(1),
    );
  });

  group('state equality', () {
    test('identical states are equal', () {
      expect(const AuthFailure('x'), const AuthFailure('x'));
      expect(const AuthAuthenticated(user), const AuthAuthenticated(user));
    });

    test('different payloads are not equal', () {
      expect(const AuthFailure('x'), isNot(const AuthFailure('y')));
    });
  });
}
