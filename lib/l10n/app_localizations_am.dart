// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get languageLabel => 'ቋንቋ';

  @override
  String get yourName => 'ስምዎ';

  @override
  String greeting(String name) {
    return 'ሰላም፣ $name!';
  }

  @override
  String cartSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'በጋሪዎ ውስጥ $count ዕቃዎች አሉ',
      one: 'በጋሪዎ ውስጥ 1 ዕቃ አለ',
      zero: 'ጋሪዎ ባዶ ነው',
    );
    return '$_temp0';
  }

  @override
  String get addItem => 'ዕቃ ጨምር';

  @override
  String get removeItem => 'ዕቃ ቀንስ';

  @override
  String cartTotal(double amount) {
    final intl.NumberFormat amountNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      name: 'ETB',
      decimalDigits: 2,
    );
    final String amountString = amountNumberFormat.format(amount);

    return 'ጠቅላላ፦ $amountString';
  }

  @override
  String todayIs(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'ዛሬ $dateString ነው';
  }

  @override
  String deliveryNote(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'pickup': 'ከሱቁ ይውሰዱ',
      'delivery': 'እቤትዎ ድረስ ይደርሳል',
      'other': 'የማድረሻ አማራጭ ይምረጡ',
    });
    return '$_temp0';
  }

  @override
  String get pickup => 'ከሱቅ መውሰድ';

  @override
  String get delivery => 'ማድረስ';
}
