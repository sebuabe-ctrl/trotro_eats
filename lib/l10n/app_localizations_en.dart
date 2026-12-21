// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get menuTitle => 'Menu';

  @override
  String get ordersTitle => 'My orders';

  @override
  String get profileTitle => 'Profile';

  @override
  String get cartTitle => 'Your cart';

  @override
  String get cartEmpty => 'Your cart is empty.';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get placeOrder => 'Place order';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get language => 'Language';

  @override
  String get offline => 'You are offline. Showing saved data.';

  @override
  String greeting(String name) {
    return 'Welcome, $name';
  }
}
