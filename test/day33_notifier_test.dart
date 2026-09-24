import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day33_lesson.dart';
import 'package:mocktail/mocktail.dart';

// Day 33 — unit tests for WeatherNotifier.
// Run:  flutter test test/day33_notifier_test.dart

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;

  setUp(() {
    repository = MockWeatherRepository();
  });

  /// Builds a container with the mock swapped in. addTearDown guarantees
  /// disposal even if the test throws.
  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [weatherRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('WeatherNotifier', () {
    test('starts in loading before the future completes', () {
      when(() => repository.fetch(any())).thenAnswer(
        (_) async => const Weather(city: 'Addis Ababa', celsius: 22),
      );

      final container = makeContainer();

      // Reading synchronously, before awaiting, must be AsyncLoading.
      expect(container.read(weatherProvider), isA<AsyncLoading<Weather>>());
    });

    test('emits data for the default city', () async {
      when(() => repository.fetch(any())).thenAnswer(
        (_) async => const Weather(city: 'Addis Ababa', celsius: 22),
      );

      final container = makeContainer();
      final result = await container.read(weatherProvider.future);

      expect(result, const Weather(city: 'Addis Ababa', celsius: 22));
      // Asserts the notifier passed the SELECTED city, not a hard-coded one.
      verify(() => repository.fetch('Addis Ababa')).called(1);
    });

    test('emits error when the repository fails', () async {
      // thenAnswer + Future.error, NOT thenThrow: a network call fails
      // asynchronously, and a synchronous throw inside build() leaves the
      // provider stuck in loading.
      when(
        () => repository.fetch(any()),
      ).thenAnswer((_) => Future<Weather>.error(const WeatherNotFound('Mars')));

      final container = makeContainer();
      // A listener keeps the provider alive for the whole test, and onError
      // stops the failure being reported as an uncaught async error.
      // Assert on the STATE rather than awaiting `weatherProvider.future`:
      // that future rethrows, and an unlistened provider can be disposed
      // mid-flight before it ever settles.
      final sub = container.listen(
        weatherProvider,
        (_, _) {},
        onError: (_, _) {},
      );
      addTearDown(sub.close);

      // Let the errored future propagate into provider state.
      await Future<void>.delayed(Duration.zero);

      final state = container.read(weatherProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<WeatherNotFound>());
    });

    test('refetches when the selected city changes', () async {
      when(() => repository.fetch('Addis Ababa')).thenAnswer(
        (_) async => const Weather(city: 'Addis Ababa', celsius: 22),
      );
      when(
        () => repository.fetch('Tokyo'),
      ).thenAnswer((_) async => const Weather(city: 'Tokyo', celsius: 18));

      final container = makeContainer();
      await container.read(weatherProvider.future);

      container.read(selectedCityProvider.notifier).select('Tokyo');
      final result = await container.read(weatherProvider.future);

      expect(result.city, 'Tokyo');
      verify(() => repository.fetch('Tokyo')).called(1);
    });

    test('does not call the repository until something watches it', () {
      when(() => repository.fetch(any())).thenAnswer(
        (_) async => const Weather(city: 'Addis Ababa', celsius: 22),
      );

      makeContainer();

      // Providers are lazy — creating the container alone triggers nothing.
      verifyNever(() => repository.fetch(any()));
    });
  });

  group('Weather value equality', () {
    test('two instances with the same fields are equal', () {
      expect(
        const Weather(city: 'London', celsius: 11.5),
        const Weather(city: 'London', celsius: 11.5),
      );
    });

    test('differing fields are not equal', () {
      expect(
        const Weather(city: 'London', celsius: 11.5),
        isNot(const Weather(city: 'London', celsius: 12)),
      );
    });
  });
}
