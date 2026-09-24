/// DAY 2: Advanced OOP (Abstract Classes, Interfaces, Mixins) & Asynchronous Dart
/// Run this script using: dart run lib/day2_advanced_dart.dart
library;

import 'dart:async';

void main() async {
  print('========================================');
  print('🚀 DAY 2: ADVANCED OOP & ASYNC DART');
  print('========================================\n');

  // 1. Abstract Classes & Interfaces (Clean Architecture Contract)
  print('1️⃣ Demonstrating Abstract Classes & Interfaces:');
  final AuthService auth = FirebaseAuthService();
  
  print('Logging in user...');
  bool success = await auth.login('user@example.com', 'secret123');
  print('Login result: $success');
  print('Current user ID: ${auth.currentUserId}\n');

  // 2. Mixins (Code Reusability)
  print('2️⃣ Demonstrating Mixins (LoggerMixin):');
  final paymentService = PaymentProcessor();
  paymentService.processPayment(99.99);
  print('');

  // 3. Asynchronous Programming with Futures & Error Handling
  int score = await calculateScore();
  print('3️⃣ Simulating API Fetch with Futures (async/await):');
  try {
    print('⏳ Fetching user profile from server...');
    final profile = await fetchUserProfile('user_101');
    print('✅ Received Profile: ${profile['name']} (${profile['email']})');
  } catch (e) {
    print('❌ Error fetching profile: $e');
  }
  print('');

  // 4. Reactive Data with Streams
  print('4️⃣ Demonstrating Streams (Real-time data stream):');
  print('📡 Listening to live market price stream (3 updates)...');
  
  final priceStream = getLiveStockPriceStream();
  await for (final price in priceStream) {
    print('   📈 Live Price Update: \$${price.toStringAsFixed(2)}');
  }

  print('\n========================================');
  print('🎉 Day 2 Advanced Concepts Mastered!');
  print('========================================');
}

// ----------------------------------------------------
// 1. ABSTRACT CLASS & INTERFACE (Contract for Auth)
// ----------------------------------------------------
abstract class AuthService {
  String? get currentUserId;
  Future<bool> login(String email, String password);
  Future<void> logout();
}

class FirebaseAuthService implements AuthService {
  String? _uid;

  @override
  String? get currentUserId => _uid;

  @override
  Future<bool> login(String email, String password) async {
    // Simulate network delay of 1 second
    await Future.delayed(const Duration(seconds: 1));
    if (password == 'secret123') {
      _uid = 'firebase_usr_9988';
      return true;
    }
    return false;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _uid = null;
  }
}

// ----------------------------------------------------
// 2. MIXINS (Adding reusable behavior without inheritance)
// ----------------------------------------------------
mixin LoggerMixin {
  void logInfo(String message) {
    print('ℹ️ [LOG ${DateTime.now().toIso8601String().substring(11, 19)}]: $message');
  }

  void logError(String error) {
    print('🚨 [ERROR]: $error');
  }
}

class PaymentProcessor with LoggerMixin {
  void processPayment(double amount) {
    logInfo('Processing payment of \$$amount...');
    logInfo('Connecting to Stripe Payment Gateway...');
    logInfo('Payment of \$$amount successfully authorized!');
  }
}

// ----------------------------------------------------
// 3. ASYNC FUTURES & SIMULATED API CALL
// ----------------------------------------------------

Future<int> calculateScore() async {
  await Future.delayed(Duration(seconds: 1));
  return 100;
}
Future<Map<String, String>> fetchUserProfile(String userId) async {
  // Simulate network latency
  await Future.delayed(const Duration(seconds: 1));
  
  if (userId.isEmpty) {
    throw Exception('Invalid User ID provided');
  }

  return {
    'id': userId,
    'name': 'Sarah Jenkins',
    'email': 'sarah.j@flutterdev.io',
    'role': 'Senior Engineer',
  };
}

// ----------------------------------------------------
// 4. STREAMS (Real-time Reactive Streams)
// ----------------------------------------------------
Stream<double> getLiveStockPriceStream() async* {
  double currentPrice = 150.0;
  for (int i = 1; i <= 3; i++) {
    await Future.delayed(const Duration(seconds: 1));
    currentPrice += (i * 2.5); // price fluctuation
    yield currentPrice;
  }
}
