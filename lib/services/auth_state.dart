import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/services/api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;

  String? get token => _token;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    notifyListeners();
  }

  void clearSession() {
    _token = null;
    notifyListeners();
  }

  /// Returns whether the server confirmed logout or had already revoked the token.
  Future<bool> logout() async {
    final current = _token;
    if (current == null) return true;

    try {
      await _apiClient.logout(token: current);
      return true;
    } on ApiException catch (error) {
      return error.statusCode == 401;
    } on http.ClientException {
      return false;
    } on TimeoutException {
      return false;
    } finally {
      if (_token == current) clearSession();
    }
  }
}
