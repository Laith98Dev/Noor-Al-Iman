import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo);

  final AuthRepository _repo;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;
  bool isLoading = false;
  String? errorMessage;
  Map<String, String> fieldErrors = {};

  bool get isLoggedIn => status == AuthStatus.authenticated;
  UserRole? get role => user?.role;

  Future<void> restore() async {
    try {
      user = await _repo.restore();
      status = user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } on ApiException catch (e) {
      if (e.isNoConnection) {
        errorMessage = e.message;
      }
      await _repo.logout();
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password, UserRole role) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      user = await _repo.login(email.trim(), password, role);
      status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.fields;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      await _repo.changePassword(oldPassword, newPassword);
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      fieldErrors = error.fields;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Called by the ApiClient when any request returns 401.
  void onUnauthorized() {
    if (status == AuthStatus.authenticated) {
      logout();
    }
  }
}
