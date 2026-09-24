import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day21_lesson.dart';

void main() {
  // A 'group' helps organize related tests
  group('SimpleCalculator Unit Tests', () {
    
    // Test 1: Addition
    test('add() should return the sum of two numbers', () {
      // 1. Arrange (Setup what we need)
      final calculator = SimpleCalculator();

      // 2. Act (Perform the action we are testing)
      final result = calculator.add(2, 3);

      // 3. Assert (Check if the result matches what we expect)
      expect(result, 5);
    });

    // Test 2: Subtraction
    test('subtract() should return the difference', () {
      final calculator = SimpleCalculator();
      expect(calculator.subtract(10, 4), 6);
    });

    // Test 3: Boolean logic
    test('isEven() should return true for even numbers', () {
      final calculator = SimpleCalculator();
      expect(calculator.isEven(4), true);
      expect(calculator.isEven(5), false);
    });

  });
}
