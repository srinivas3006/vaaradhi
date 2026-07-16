import 'package:flutter/foundation.dart';

/// Simple app-wide state singleton. In a real app this would be backed by
/// shared_preferences / a backend, but for this frontend-only clone an
/// in-memory ChangeNotifier is enough to wire screens together.
class AppState extends ChangeNotifier {
  AppState._internal();
  static final AppState instance = AppState._internal();

  String language = 'English';
  int coins = 120;
  bool isLoggedIn = false;
  String userName = 'Guest User';
  String userPhone = '';
  final Set<String> readArticleIds = {};

  void setLanguage(String lang) {
    language = lang;
    notifyListeners();
  }

  void login(String phone) {
    isLoggedIn = true;
    userPhone = phone;
    userName = 'Vasu';
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    userName = 'Guest User';
    userPhone = '';
    notifyListeners();
  }

  /// Awards coins the first time an article is opened (mock "read reward").
  bool rewardForReading(String articleId) {
    if (readArticleIds.contains(articleId)) return false;
    readArticleIds.add(articleId);
    coins += 2;
    notifyListeners();
    return true;
  }

  void addCoins(int amount) {
    coins += amount;
    notifyListeners();
  }
}
