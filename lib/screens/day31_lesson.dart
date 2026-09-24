import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// =====================================================================
// DAY 31: MODERN RIVERPOD — Notifier & AsyncNotifier
// ---------------------------------------------------------------------
// Day 10 used StateProvider. It is fine for a bool or an int, but it has
// no home for LOGIC — you end up writing
//     ref.read(cartProvider.notifier).state = [...old, item];
// inside a button callback, and business rules leak into the UI.
//
// Riverpod 2.x introduced, and 3.x standardises on, two classes:
//
//   Notifier<T>        synchronous state + methods that mutate it
//   AsyncNotifier<T>   state that is loaded asynchronously
//
// Both expose `build()` which returns the INITIAL state, and both let you
// write real methods. The UI then only calls intent-shaped methods
// (`addToCart`, `retry`) and never assigns to `.state` directly.
//
// NOTE: legacy providers (StateProvider, StateNotifierProvider,
// ChangeNotifierProvider) still exist in Riverpod 3 but now live in
// `package:flutter_riverpod/legacy.dart`. Treat them as deprecated.
// =====================================================================

// ---------------------------------------------------------------------
// PART 1 — Notifier<T> : synchronous state with behaviour
// ---------------------------------------------------------------------

class CartNotifier extends Notifier<List<String>> {
  // build() replaces the old constructor + initial value. It runs lazily the
  // first time something watches this provider.
  @override
  List<String> build() => const [];

  // State is immutable: never do `state.add(x)`. Riverpod compares the old
  // and new object by identity, so mutating in place changes nothing on
  // screen. Always assign a NEW list.
  void add(String item) => state = [...state, item];

  void remove(String item) =>
      state = state.where((e) => e != item).toList(growable: false);

  void clear() => state = const [];

  // Derived logic belongs here, not in the widget.
  bool contains(String item) => state.contains(item);
}

final cartProvider = NotifierProvider<CartNotifier, List<String>>(
  CartNotifier.new,
);

// A derived provider. It recomputes only when `cartProvider` actually changes,
// and widgets watching it do not rebuild when unrelated state moves.
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).length;
});

// ---------------------------------------------------------------------
// PART 2 — a fake repository so the lesson is deterministic
// ---------------------------------------------------------------------

/// A typed failure. Compare this with `throw Exception('error')`: the UI can
/// now switch on the *kind* of problem and show a useful message.
sealed class QuoteFailure implements Exception {
  const QuoteFailure(this.message);
  final String message;
}

class NetworkFailure extends QuoteFailure {
  const NetworkFailure() : super('No internet connection.');
}

class ServerFailure extends QuoteFailure {
  const ServerFailure(this.statusCode) : super('Server error ($statusCode).');
  final int statusCode;
}

class QuoteRepository {
  static const _quotes = [
    'Simplicity is the soul of efficiency.',
    'Make it work, make it right, make it fast.',
    'Programs must be written for people to read.',
    'Premature optimisation is the root of all evil.',
    'Deleted code is debugged code.',
  ];

  /// When [shouldFail] is true we throw, so you can exercise the error UI.
  Future<List<String>> fetchQuotes({required bool shouldFail}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (shouldFail) {
      throw Random().nextBool()
          ? const NetworkFailure()
          : const ServerFailure(500);
    }
    final list = [..._quotes]..shuffle();
    return list.take(3).toList();
  }
}

final quoteRepositoryProvider = Provider((ref) => QuoteRepository());

/// Toggling this invalidates nothing by itself — the notifier watches it, so
/// flipping it causes the AsyncNotifier to re-run build().
final simulateFailureProvider = NotifierProvider<FailureToggle, bool>(
  FailureToggle.new,
);

class FailureToggle extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

// ---------------------------------------------------------------------
// PART 3 — AsyncNotifier<T> : async state done properly
// ---------------------------------------------------------------------

class QuotesNotifier extends AsyncNotifier<List<String>> {
  // Riverpod wraps this future for you: while it runs the state is
  // AsyncLoading, on success AsyncData, on throw AsyncError. You never write
  // `isLoading` or `errorMessage` fields by hand again.
  @override
  Future<List<String>> build() async {
    final shouldFail = ref.watch(simulateFailureProvider);
    final repo = ref.watch(quoteRepositoryProvider);
    return repo.fetchQuotes(shouldFail: shouldFail);
  }

  /// Manual refresh that keeps the old data visible while reloading.
  Future<void> refresh() async {
    // invalidateSelf() re-runs build(). Riverpod keeps the previous AsyncData
    // attached to the new AsyncLoading, so the list stays on screen instead of
    // flashing empty. Awaiting `future` lets callers (e.g. RefreshIndicator)
    // know when the reload finished.
    ref.invalidateSelf();
    await future;
  }

  /// Same job written by hand, for when you need custom arguments.
  Future<void> reloadManually() async {
    // AsyncValue.guard runs the future and converts a throw into AsyncError
    // automatically — no try/catch, and errors can never be swallowed.
    state = await AsyncValue.guard(() {
      return ref
          .read(quoteRepositoryProvider)
          .fetchQuotes(shouldFail: ref.read(simulateFailureProvider));
    });
  }
}

final quotesProvider = AsyncNotifierProvider<QuotesNotifier, List<String>>(
  QuotesNotifier.new,
);

// =====================================================================
// THE LESSON UI
// =====================================================================

class Day31LessonView extends ConsumerWidget {
  const Day31LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.listen runs SIDE EFFECTS (snackbars, navigation, dialogs).
    // Never show a snackbar from inside build() — build can run many times.
    ref.listen<AsyncValue<List<String>>>(quotesProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        final error = next.error;
        final message = error is QuoteFailure
            ? error.message
            : 'Something went wrong.';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.water_drop, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 31: Notifier & AsyncNotifier'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 31 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 16),
          _NotifierSection(),
          _AsyncNotifierSection(),
          _MistakesCard(),
        ],
      ),
    );
  }
}

class _NotifierSection extends ConsumerWidget {
  const _NotifierSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch => rebuild when it changes.
    final cart = ref.watch(cartProvider);
    final count = ref.watch(cartCountProvider);

    return _Section(
      title: '1. Notifier<T> — synchronous state',
      subtitle: 'The widget calls methods; it never assigns to .state',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Badge.count(
                count: count,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              const SizedBox(width: 12),
              Text('$count item${count == 1 ? '' : 's'} in cart'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final item in ['Keyboard', 'Mouse', 'Monitor'])
                FilledButton.tonal(
                  // read (not watch) inside a callback — you want the current
                  // value once, not a subscription.
                  onPressed: () => ref.read(cartProvider.notifier).add(item),
                  child: Text('+ $item'),
                ),
              OutlinedButton(
                onPressed: () => ref.read(cartProvider.notifier).clear(),
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (cart.isEmpty)
            const Text(
              'Cart is empty.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            )
          else
            Wrap(
              spacing: 8,
              children: [
                for (final item in cart)
                  Chip(
                    label: Text(item),
                    onDeleted: () =>
                        ref.read(cartProvider.notifier).remove(item),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _AsyncNotifierSection extends ConsumerWidget {
  const _AsyncNotifierSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotes = ref.watch(quotesProvider);
    final failing = ref.watch(simulateFailureProvider);

    return _Section(
      title: '2. AsyncNotifier<T> — loading / data / error for free',
      subtitle: 'Flip the switch to make the fake API throw',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Simulate failure'),
            subtitle: const Text('Re-runs build() and lands in AsyncError'),
            value: failing,
            onChanged: (_) =>
                ref.read(simulateFailureProvider.notifier).toggle(),
          ),
          const Divider(),
          // During a refresh the previous data is still in `quotes`, so show a
          // thin bar rather than replacing the list with a spinner.
          if (quotes.isLoading && quotes.hasValue)
            const LinearProgressIndicator(minHeight: 2),
          SizedBox(
            height: 180,
            // .when forces you to handle ALL THREE branches. The error branch
            // is the one most beginners leave as `Text('$e')` — give it a
            // message and a retry button instead.
            child: quotes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _ErrorView(
                error: error,
                onRetry: () => ref.invalidate(quotesProvider),
              ),
              data: (list) => ListView(
                children: [
                  for (final q in list)
                    ListTile(
                      leading: const Icon(Icons.format_quote),
                      title: Text(q),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  // invalidate() throws the cached value away; the next watch
                  // rebuilds it from scratch.
                  onPressed: () => ref.invalidate(quotesProvider),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('invalidate()'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => ref.read(quotesProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('refresh()'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () =>
                      ref.read(quotesProvider.notifier).reloadManually(),
                  icon: const Icon(Icons.shield_outlined),
                  label: const Text('guard()'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // isLoading stays true during refresh() while data is still shown,
          // which is exactly how pull-to-refresh should feel.
          Text(
            'isLoading: ${quotes.isLoading}   hasValue: ${quotes.hasValue}   '
            'hasError: ${quotes.hasError}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

/// A reusable error view. Note it switches on the *type* of failure — this is
/// only possible because the repository throws typed errors.
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, message) = switch (error) {
      NetworkFailure() => (Icons.wifi_off, 'You appear to be offline.'),
      ServerFailure(:final statusCode) => (
        Icons.cloud_off,
        'Our server had a problem ($statusCode). Try again shortly.',
      ),
      _ => (Icons.error_outline, 'Unexpected error. Please try again.'),
    };

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.redAccent),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _MistakesCard extends StatelessWidget {
  const _MistakesCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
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
              '• Mutating state in place (state.add(x)). Riverpod compares by '
              'identity — always assign a new object.',
            ),
            Text(
              '• ref.watch inside a button callback. Use ref.read there; '
              'watch belongs in build().',
            ),
            Text(
              '• Leaving the error branch of .when as Text(\'\$error\'). Map '
              'typed failures to human messages plus a retry action.',
            ),
            Text(
              '• Showing a SnackBar from build(). Use ref.listen for side '
              'effects.',
            ),
            Text(
              '• try/catch inside a notifier that swallows the error. '
              'AsyncValue.guard captures it into state instead.',
            ),
          ],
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
