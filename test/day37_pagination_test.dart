import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day37_lesson.dart';

// Day 37 — pagination.
// Run:  flutter test test/day37_pagination_test.dart

/// Every request stays pending until the test completes it, so tests control
/// the exact order responses arrive in.
class ControlledRepository implements ArticleRepository {
  final requests = <({int page, Completer<List<Article>> completer})>[];

  @override
  Future<List<Article>> fetchPage({required int page, required int pageSize}) {
    final completer = Completer<List<Article>>();
    requests.add((page: page, completer: completer));
    return completer.future;
  }
}

List<Article> pageOf(int page, [int count = articlesPageSize]) => [
  for (var i = 0; i < count; i++)
    Article((page - 1) * articlesPageSize + i + 1, 'Article'),
];

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  ProviderContainer makeContainer(ArticleRepository repository) {
    final container = ProviderContainer(
      overrides: [articleRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Keeps the provider alive; unlistened providers can be disposed mid-test.
    final sub = container.listen(
      articlesProvider,
      (_, _) {},
      onError: (_, _) {},
    );
    addTearDown(sub.close);
    return container;
  }

  FakeArticleRepository fastRepo({int total = 40}) =>
      FakeArticleRepository(total: total, latency: Duration.zero);

  group('loading pages', () {
    test('build() loads the first page', () async {
      final container = makeContainer(fastRepo());

      final state = await container.read(articlesProvider.future);

      expect(state.items, hasLength(15));
      expect(state.nextPage, 2);
      expect(state.hasMore, isTrue);
    });

    test('loadMore() appends the next page', () async {
      final container = makeContainer(fastRepo());
      await container.read(articlesProvider.future);

      await container.read(articlesProvider.notifier).loadMore();

      final state = container.read(articlesProvider).requireValue;
      expect(state.items, hasLength(30));
      expect(state.items.last.id, 30);
      expect(state.nextPage, 3);
    });

    test('a short page marks the end and stops further requests', () async {
      final repo = fastRepo(total: 40);
      final container = makeContainer(repo);
      await container.read(articlesProvider.future);
      final notifier = container.read(articlesProvider.notifier);

      await notifier.loadMore();
      await notifier.loadMore();
      final state = container.read(articlesProvider).requireValue;
      expect(state.items, hasLength(40));
      expect(state.hasMore, isFalse);

      final requestsAtEnd = repo.requestCount;
      await notifier.loadMore();
      expect(repo.requestCount, requestsAtEnd);
    });

    test(
      'an exact multiple of the page size needs one empty request',
      () async {
        final container = makeContainer(fastRepo(total: 30));
        await container.read(articlesProvider.future);
        final notifier = container.read(articlesProvider.notifier);

        await notifier.loadMore();
        expect(container.read(articlesProvider).requireValue.hasMore, isTrue);

        await notifier.loadMore();
        final state = container.read(articlesProvider).requireValue;
        expect(state.items, hasLength(30));
        expect(state.hasMore, isFalse);
      },
    );
  });

  group('guards', () {
    test('rapid calls while a page is loading send only one request', () async {
      final repo = ControlledRepository();
      final container = makeContainer(repo);
      container.read(articlesProvider);
      repo.requests.single.completer.complete(pageOf(1));
      await container.read(articlesProvider.future);

      final notifier = container.read(articlesProvider.notifier);
      // Simulates the scroll listener firing repeatedly during one fling.
      unawaited(notifier.loadMore());
      unawaited(notifier.loadMore());
      unawaited(notifier.loadMore());

      expect(repo.requests.where((r) => r.page == 2), hasLength(1));
      expect(
        container.read(articlesProvider).requireValue.isLoadingMore,
        isTrue,
      );
    });
  });

  group('errors', () {
    test('a failed first page is a full error state', () async {
      final repo = fastRepo()..failNextRequest = true;
      final container = makeContainer(repo);

      await settle();

      expect(container.read(articlesProvider).hasError, isTrue);
    });

    test('a failed next page keeps the loaded items', () async {
      final repo = fastRepo();
      final container = makeContainer(repo);
      await container.read(articlesProvider.future);

      repo.failNextRequest = true;
      await container.read(articlesProvider.notifier).loadMore();

      final value = container.read(articlesProvider);
      expect(value.hasError, isFalse, reason: 'page 1 must stay on screen');
      expect(value.requireValue.items, hasLength(15));
      expect(value.requireValue.loadMoreError, isA<PageLoadFailure>());
      expect(value.requireValue.isLoadingMore, isFalse);
    });

    test('scrolling does not retry a failed page on its own', () async {
      final repo = fastRepo();
      final container = makeContainer(repo);
      await container.read(articlesProvider.future);
      repo.failNextRequest = true;
      await container.read(articlesProvider.notifier).loadMore();
      final requestsAfterFailure = repo.requestCount;

      await container.read(articlesProvider.notifier).loadMore();

      expect(repo.requestCount, requestsAfterFailure);
    });

    test('retry() clears the error and loads the same page', () async {
      final repo = fastRepo();
      final container = makeContainer(repo);
      await container.read(articlesProvider.future);
      repo.failNextRequest = true;
      await container.read(articlesProvider.notifier).loadMore();

      await container.read(articlesProvider.notifier).retry();

      final state = container.read(articlesProvider).requireValue;
      expect(state.loadMoreError, isNull);
      expect(state.items, hasLength(30));
      expect(state.items[15].id, 16, reason: 'no page was skipped');
    });
  });

  group('refresh', () {
    test('restarts from page 1', () async {
      final container = makeContainer(fastRepo());
      await container.read(articlesProvider.future);
      await container.read(articlesProvider.notifier).loadMore();

      await container.read(articlesProvider.notifier).refresh();

      final state = container.read(articlesProvider).requireValue;
      expect(state.items, hasLength(15));
      expect(state.nextPage, 2);
    });

    test('a page that arrives after a refresh is discarded', () async {
      final repo = ControlledRepository();
      final container = makeContainer(repo);
      container.read(articlesProvider);
      repo.requests[0].completer.complete(pageOf(1));
      await container.read(articlesProvider.future);
      final notifier = container.read(articlesProvider.notifier);

      // Page 2 is requested, then the user pulls to refresh before it lands.
      unawaited(notifier.loadMore());
      final refreshing = notifier.refresh();
      await settle();

      final page2 = repo.requests.firstWhere((r) => r.page == 2);
      final freshPage1 = repo.requests.lastWhere((r) => r.page == 1);
      freshPage1.completer.complete(pageOf(1));
      await refreshing;

      // The stale response finally arrives.
      page2.completer.complete(pageOf(2));
      await settle();

      final state = container.read(articlesProvider).requireValue;
      expect(state.items, hasLength(15), reason: 'stale page 2 not appended');
      expect(state.nextPage, 2);
      expect(state.isLoadingMore, isFalse);
    });
  });

  group('Day37LessonView', () {
    Future<void> pumpLesson(WidgetTester tester, ArticleRepository repo) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [articleRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: Day37LessonView()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('scrolling to the bottom loads every page', (tester) async {
      await pumpLesson(tester, fastRepo(total: 40));

      await tester.scrollUntilVisible(
        find.textContaining("You've reached the end"),
        600,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 100,
      );

      expect(find.text("You've reached the end · 40 articles"), findsOneWidget);
    });

    testWidgets('a failed page shows Retry in the footer, then recovers', (
      tester,
    ) async {
      final repo = fastRepo(total: 40);
      await pumpLesson(tester, repo);
      repo.failNextRequest = true;

      await tester.scrollUntilVisible(
        find.text("Couldn't load more articles."),
        600,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 50,
      );
      // Loaded articles are still in the list above the error.
      expect(find.text('Article #15'), findsOneWidget);

      await tester.ensureVisible(find.text('Retry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load more articles."), findsNothing);
      expect(find.text('Article #16'), findsOneWidget);
    });

    testWidgets('a failed first page shows a full-screen error', (
      tester,
    ) async {
      await pumpLesson(tester, fastRepo()..failNextRequest = true);

      expect(find.text("Couldn't load articles."), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Article #1'), findsOneWidget);
    });
  });
}
