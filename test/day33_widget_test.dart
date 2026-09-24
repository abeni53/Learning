import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day33_lesson.dart';
import 'package:mocktail/mocktail.dart';

// Day 33 — widget tests for Day33LessonView.
// Run:  flutter test test/day33_widget_test.dart

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;

  setUp(() {
    repository = MockWeatherRepository();
  });

  Future<void> pumpLesson(WidgetTester tester) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [weatherRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: Day33LessonView()),
      ),
    );
  }

  testWidgets('shows a spinner while loading, then the temperature', (
    tester,
  ) async {
    when(() => repository.fetch(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return const Weather(city: 'Addis Ababa', celsius: 22);
    });

    await pumpLesson(tester);

    // One frame in: the future has not completed yet.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let the timer and rebuilds finish.
    await tester.pumpAndSettle();

    expect(find.text('22.0°C'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a friendly message when the city is unknown', (
    tester,
  ) async {
    when(
      () => repository.fetch(any()),
    ).thenAnswer((_) => Future<Weather>.error(const WeatherNotFound('Mars')));

    await pumpLesson(tester);
    await tester.pumpAndSettle();

    expect(find.text('No weather station in Mars.'), findsOneWidget);
  });

  testWidgets('tapping a city chip refetches for that city', (tester) async {
    when(
      () => repository.fetch('Addis Ababa'),
    ).thenAnswer((_) async => const Weather(city: 'Addis Ababa', celsius: 22));
    when(
      () => repository.fetch('Tokyo'),
    ).thenAnswer((_) async => const Weather(city: 'Tokyo', celsius: 18));

    await pumpLesson(tester);
    await tester.pumpAndSettle();
    expect(find.text('22.0°C'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tokyo'));
    await tester.pumpAndSettle();

    expect(find.text('18.0°C'), findsOneWidget);
    verify(() => repository.fetch('Tokyo')).called(1);
  });
}
