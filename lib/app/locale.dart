import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gives Flutter's built-in texts in English when the app is in Twi,
/// because Flutter ships no Twi translations for them.
class TwiFallbackDelegate<T> extends LocalizationsDelegate<T> {
  const TwiFallbackDelegate(this.english);

  final LocalizationsDelegate<T> english;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tw';

  @override
  Future<T> load(Locale locale) => english.load(const Locale('en'));

  @override
  bool shouldReload(TwiFallbackDelegate<T> old) => false;
}

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null; // null means "follow the phone".

  void set(Locale? locale) => state = locale;
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
