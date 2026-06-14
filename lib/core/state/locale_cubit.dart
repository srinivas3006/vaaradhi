import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const _languageKey = 'selected_language';

  LocaleCubit() : super(const Locale('te')) {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLangCode = prefs.getString(_languageKey);
      if (savedLangCode != null) {
        emit(Locale(savedLangCode));
      }
    } catch (e) {
      debugPrint('Failed to load language: $e');
    }
  }

  Future<void> changeLanguage(Locale newLocale) async {
    if (newLocale.languageCode == state.languageCode) return;
    
    emit(newLocale);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, newLocale.languageCode);
    } catch (e) {
      debugPrint('Failed to save language: $e');
    }
  }
}
