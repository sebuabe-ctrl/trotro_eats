// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Twi (`tw`).
class AppLocalizationsTw extends AppLocalizations {
  AppLocalizationsTw([String locale = 'tw']) : super(locale);

  @override
  String get menuTitle => 'Nnuane';

  @override
  String get ordersTitle => 'Nea mato';

  @override
  String get profileTitle => 'Me ho nsɛm';

  @override
  String get cartTitle => 'Wo kɛntɛn';

  @override
  String get cartEmpty => 'Biribi nni wo kɛntɛn mu.';

  @override
  String get addToCart => 'Fa gu kɛntɛn mu';

  @override
  String get placeOrder => 'Tɔ';

  @override
  String get signIn => 'Kɔ mu';

  @override
  String get signOut => 'Fi mu';

  @override
  String get language => 'Kasa';

  @override
  String get offline => 'Intanɛt nni hɔ. Yɛrekyerɛ nea yɛakora.';

  @override
  String greeting(String name) {
    return 'Akwaaba, $name';
  }
}
