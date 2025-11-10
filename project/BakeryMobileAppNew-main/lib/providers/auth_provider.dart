import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  String _token = '';

  // Получить токен
  String get token => _token;

  // Установить новый токен
  void setToken(String newToken) {
    _token = newToken;
    notifyListeners(); // 🔥 уведомляем всех слушателей, что токен изменился
  }

  // Очистить токен при выходе
  void clearToken() {
    _token = '';
    notifyListeners();
  }
}
