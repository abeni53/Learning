import 'package:dio/dio.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../models/quote_model.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  final Dio dio;

  QuoteRepositoryImpl({required this.dio});

  @override
  Future<Quote> getRandomQuote() async {
    try {
      final response = await dio.get('https://dummyjson.com/quotes/random');
      return QuoteModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch quote');
    }
  }
}
