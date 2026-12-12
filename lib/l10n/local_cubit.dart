import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The selected app language. A `null` locale means "follow the device".
class LocaleState extends Equatable {
  const LocaleState({this.locale, this.isLoaded = false});

  final Locale? locale;
  final bool isLoaded;

  @override
  List<Object?> get props => [locale, isLoaded];
}

/// Persists and broadcasts the app language so switching is instant and
/// survives restarts. It does not touch the authentication session.
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState());

  static const String _storageKey = 'app_locale';
  static const String systemValue = 'system';

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    emit(LocaleState(locale: _fromStorageValue(saved), isLoaded: true));
  }

  Future<void> setLocale(Locale? locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, locale?.languageCode ?? systemValue);
    emit(LocaleState(locale: locale, isLoaded: true));
  }

  static Locale? _fromStorageValue(String? raw) {
    if (raw == null || raw.isEmpty || raw == systemValue) return null;
    final code = raw.split('_').first.toLowerCase();
    for (final locale in supportedLocales) {
      if (locale.languageCode == code) return locale;
    }
    return null;
  }
}
