import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language picked in the app. Null follows the phone's language.
final appLocale = ValueNotifier<Locale?>(null);

const _key = 'language';

Future<void> loadLanguage() async {
  final code = (await SharedPreferences.getInstance()).getString(_key);
  appLocale.value = code == null ? null : Locale(code);
}

Future<void> setLanguage(String code) async {
  appLocale.value = Locale(code);
  await (await SharedPreferences.getInstance()).setString(_key, code);
}
