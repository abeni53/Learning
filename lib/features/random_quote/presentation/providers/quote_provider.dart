import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/quote_repository_impl.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';

// 1. Provide the Dio instance
final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

// 2. Provide the Repository (Injecting Dio into it)
// Notice we return the Abstract QuoteRepository, not the Impl!
final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return QuoteRepositoryImpl(dio: dio);
});

// 3. Provide the Future (The actual state the UI will listen to)
final randomQuoteProvider = FutureProvider.autoDispose<Quote>((ref) async {
  final repository = ref.watch(quoteRepositoryProvider);
  return await repository.getRandomQuote();
});
