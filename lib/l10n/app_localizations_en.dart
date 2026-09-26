// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageLabel => 'Language';

  @override
  String get yourName => 'Your name';

  @override
  String greeting(String name) {
    return 'Hello, $name!';
  }

  @override
  String cartSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in your cart',
      one: '1 item in your cart',
      zero: 'Your cart is empty',
    );
    return '$_temp0';
  }

  @override
  String get addItem => 'Add item';

  @override
  String get removeItem => 'Remove item';

  @override
  String cartTotal(double amount) {
    final intl.NumberFormat amountNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      name: 'ETB',
      decimalDigits: 2,
    );
    final String amountString = amountNumberFormat.format(amount);

    return 'Total: $amountString';
  }

  @override
  String todayIs(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Today is $dateString';
  }

  @override
  String deliveryNote(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'pickup': 'Pick up at the store',
      'delivery': 'Delivered to your door',
      'other': 'Choose a delivery option',
    });
    return '$_temp0';
  }

  @override
  String get pickup => 'Pick up';

  @override
  String get delivery => 'Delivery';
}
