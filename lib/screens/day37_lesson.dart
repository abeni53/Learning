import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// =====================================================================
// DAY 37: PAGINATION & INFINITE SCROLL
// ---------------------------------------------------------------------
// APIs rarely return everything at once. They return a PAGE, and the app
// asks for the next one as the user nears the bottom. Nearly every
// take-home assignment includes this, and it is easy to get subtly wrong.
//
// The moving parts:
//   1. State that remembers items, the next page number and whether more
//      pages exist.
//   2. A ScrollController that asks for more before the user hits the end.
//   3. Guards so one scroll does not fire five identical requests.
//   4. Two different error UIs: a failed FIRST page has nothing to show;
//      a failed NEXT page must keep what is already on screen.
//   5. Discarding a response that arrives after the list was refreshed.
//
// Tests: test/day37_pagination_test.dart
// =====================================================================

// ---------------------------------------------------------------------
// DATA
// ---------------------------------------------------------------------

class Article {
  const Article(this.id, this.title);

  final int id;
  final String title;

  @override
  bool operator ==(Object other) => other is Article && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class PageLoadFailure implements Exception {
  const PageLoadFailure();
}

abstract class ArticleRepository {
  /// Pages are 1-based. Returns fewer than [pageSize] items on the last page.
  Future<List<Article>> fetchPage({required int page, required int pageSize});
}

/// Stands in for a paginated API such as `/articles?page=2&limit=15`.
class FakeArticleRepository implements ArticleRepository {
  FakeArticleRepository({
    this.total = 57,
    this.latency = const Duration(milliseconds: 700),
  });

  final int total;
  final Duration latency;

  int requestCount = 0;

  /// One-shot: the next request throws, then this resets itself.
  bool failNextRequest = false;

  @override
  Future<List<Article>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    requestCount++;
    await Future<void>.delayed(latency);

    if (failNextRequest) {
      failNextRequest = false;
      throw const PageLoadFailure();
    }

    final start = (page - 1) * pageSize;
    final end = min(start + pageSize, total);
    return [
      for (var i = start; i < end; i++) Article(i + 1, 'Article #${i + 1}'),
    ];
  }
}

final articleRepositoryProvider = Provider<ArticleRepository>(
  (ref) => FakeArticleRepository(),
);

// ---------------------------------------------------------------------
// STATE
// ---------------------------------------------------------------------

const articlesPageSize = 15;

class PagedState<T> {
  const PagedState({
    required this.items,
    required this.nextPage,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<T> items;
  final int nextPage;
  final bool hasMore;
  final bool isLoadingMore;

  /// Set when a NEXT page fails. Items stay; the footer offers a retry.
  final Object? loadMoreError;

  PagedState<T> copyWith({
    List<T>? items,
    int? nextPage,
    bool? hasMore,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearError = false,
  }) {
    return PagedState(
      items: items ?? this.items,
      nextPage: nextPage ?? this.nextPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearError ? null : loadMoreError ?? this.loadMoreError,
    );
  }
}

class ArticlesNotifier extends AsyncNotifier<PagedState<Article>> {
  /// Loads page 1. A failure here becomes AsyncError: there is nothing to show.
  @override
  Future<PagedState<Article>> build() async {
    final first = await ref
        .watch(articleRepositoryProvider)
        .fetchPage(page: 1, pageSize: articlesPageSize);
    return PagedState(
      items: first,
      nextPage: 2,
      // A short page means the end. Costs one extra empty request when the
      // total is an exact multiple of the page size; APIs that return a total
      // count avoid that.
      hasMore: first.length == articlesPageSize,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    // Each guard stops a duplicate or pointless request. The scroll listener
    // fires many times per second, so without these one fling means ten calls.
    if (current == null ||
        state.isLoading ||
        current.isLoadingMore ||
        !current.hasMore ||
        current.loadMoreError != null) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    // Captured BEFORE awaiting. The notifier object survives rebuilds and
    // `ref` always returns the newest one, so checking `ref.mounted` later
    // would pass even after a refresh. The captured ref goes unmounted.
    final requestRef = ref;

    try {
      final page = await ref
          .read(articleRepositoryProvider)
          .fetchPage(page: current.nextPage, pageSize: articlesPageSize);

      // The list was refreshed while this was in flight: drop the stale page
      // instead of appending page N onto a list that restarted at page 1.
      if (!requestRef.mounted) return;

      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page],
          nextPage: current.nextPage + 1,
          hasMore: page.length == articlesPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      if (!requestRef.mounted) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: error),
      );
    }
  }

  /// Clears a next-page error and tries that same page again.
  Future<void> retry() async {
    final current = state.value;
    if (current == null || current.loadMoreError == null) return;
    state = AsyncData(current.copyWith(clearError: true));
    await loadMore();
  }

  /// Starts again from page 1. Awaitable so a RefreshIndicator knows when
  /// to stop spinning.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final articlesProvider =
    AsyncNotifierProvider<ArticlesNotifier, PagedState<Article>>(
      ArticlesNotifier.new,
      // Riverpod 3 silently retries a failing build() up to 10 times. Here
      // the user decides via "Try again", so turn that off.
      retry: (_, _) => null,
    );

// =====================================================================
// THE LESSON UI
// =====================================================================

class Day37LessonView extends ConsumerStatefulWidget {
  const Day37LessonView({super.key});

  @override
  ConsumerState<Day37LessonView> createState() => _Day37LessonViewState();
}

class _Day37LessonViewState extends ConsumerState<Day37LessonView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // extentAfter = pixels of content still below the viewport. Starting
    // the request ~500px early means the user rarely sees the spinner.
    if (_scrollController.position.extentAfter < 500) {
      ref.read(articlesProvider.notifier).loadMore();
    }
  }

  void _failNextRequest() {
    final repository = ref.read(articleRepositoryProvider);
    if (repository is FakeArticleRepository) {
      repository.failNextRequest = true;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'The next request will fail. Scroll down to trigger it.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(articlesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.all_inclusive, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 37: Pagination'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Make the next request fail',
            icon: const Icon(Icons.wifi_off),
            onPressed: _failNextRequest,
          ),
          IconButton(
            tooltip: 'How it works',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => const _LessonNotes(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _StatusBar(state: articles.value),
          const Divider(height: 1),
          Expanded(
            child: articles.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _FirstPageError(
                onRetry: () => ref.read(articlesProvider.notifier).refresh(),
              ),
              data: (paged) => RefreshIndicator(
                onRefresh: () => ref.read(articlesProvider.notifier).refresh(),
                child: ListView.builder(
                  controller: _scrollController,
                  // Lets pull-to-refresh work even when the list is short.
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: paged.items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == paged.items.length) {
                      return _ListFooter(
                        state: paged,
                        onRetry: () =>
                            ref.read(articlesProvider.notifier).retry(),
                      );
                    }
                    final article = paged.items[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${article.id}')),
                      title: Text(article.title),
                      subtitle: Text('Page ${(index ~/ articlesPageSize) + 1}'),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.state});

  final PagedState<Article>? state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final text = s == null
        ? 'Loading page 1…'
        : '${s.items.length} loaded · next page ${s.nextPage} · '
              'hasMore: ${s.hasMore} · loadingMore: ${s.isLoadingMore}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Text(
        text,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onRetry});

  final PagedState<Article> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (state.loadMoreError != null) {
      child = Column(
        children: [
          const Text("Couldn't load more articles."),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      );
    } else if (state.hasMore) {
      child = const SizedBox(
        height: 28,
        width: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else {
      child = Text(
        "You've reached the end · ${state.items.length} articles",
        style: const TextStyle(color: Colors.grey),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(child: child),
    );
  }
}

class _FirstPageError extends StatelessWidget {
  const _FirstPageError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          const Text("Couldn't load articles."),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Lesson notes (opened from the book icon)
// ---------------------------------------------------------------------

class _LessonNotes extends StatelessWidget {
  const _LessonNotes();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: const [
          _Heading('How it works'),
          _Body(
            '1. build() loads page 1.\n'
            '2. The ScrollController calls loadMore() when fewer than 500px '
            'remain below the screen.\n'
            '3. loadMore() appends the page and bumps nextPage.\n'
            '4. A page shorter than the page size means there are no more.',
          ),
          _Heading('Try it'),
          _Body(
            '• Scroll to the bottom: 57 articles arrive in 4 pages.\n'
            '• Tap the wifi icon, then scroll: the failed page shows an '
            'inline Retry and the loaded items stay.\n'
            '• Pull down to refresh: the list restarts from page 1.',
          ),
          _Heading('Two kinds of error'),
          _Body(
            'First page fails: nothing to show, so a full-screen error with '
            'Try again (AsyncError).\n\n'
            'Next page fails: you already have items. Replacing them with an '
            'error screen would throw away what the user was reading. Keep '
            'the data and store the error beside it (loadMoreError).',
          ),
          _Heading('The stale-response trap'),
          _Body(
            'You scroll (page 3 requested), then pull to refresh before it '
            'arrives. Page 1 comes back, then the late page 3 lands and gets '
            'appended — duplicates and gaps.\n\n'
            'Fix: capture `ref` before awaiting and check `requestRef.mounted` '
            'after. In Riverpod 3 the notifier object survives a rebuild and '
            '`ref` always returns the newest one, so checking `ref.mounted` '
            'directly would NOT catch this.',
          ),
          _Heading('Riverpod 3 retries for you'),
          _Body(
            'If build() throws an Exception, Riverpod 3 quietly retries it up '
            'to 10 times (200ms, 400ms, 800ms… up to 6.4s) before showing '
            'the error. Great for a flaky network; confusing when you want '
            'the user to decide. This lesson passes `retry: (_, _) => null` '
            'to turn it off. It only applies to build(): loadMore() errors '
            'are yours to handle.',
          ),
          _Heading('Common mistakes'),
          _Body(
            '• No isLoadingMore guard — one fling fires a dozen requests.\n'
            '• Replacing the whole list with an error when page 5 fails.\n'
            '• Triggering loadMore from inside itemBuilder. build must not '
            'have side effects; use the ScrollController.\n'
            '• A first page too short to fill the screen: no scroll, so '
            'loadMore never fires. Use a page size bigger than one screen, '
            'or check maxScrollExtent == 0 after the first load.\n'
            '• Forgetting AlwaysScrollableScrollPhysics, so pull-to-refresh '
            'does nothing on a short list.\n'
            '• Not disposing the ScrollController.',
          ),
          _Heading('Interview questions'),
          _QA(
            'How would you implement infinite scroll?',
            'Hold items, the next page and a hasMore flag in state. Listen to '
                'a ScrollController and request the next page when the '
                'remaining extent drops below a threshold. Guard against '
                'duplicate requests with an isLoadingMore flag, append '
                'results, and stop when a page comes back short.',
          ),
          _QA(
            'How do you handle an error while loading page 3?',
            'Keep pages 1 and 2 on screen, store the error in state, and '
                'show a retry in the list footer. Only the first page\'s '
                'failure deserves a full-screen error.',
          ),
          _QA(
            'Offset or cursor pagination?',
            'Offset (page=3) is simple and allows jumping to a page, but if '
                'items are inserted while you scroll you get duplicates or '
                'skips. Cursor pagination (after=<last id>) is stable for '
                'feeds that change, which is why social apps use it.',
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 13, height: 1.4));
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
