import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:visamanager/services/auth_service.dart';

class Authprovider extends ChangeNotifier {
  final _authService = AuthService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<User?> login({required String email, required String password}) async {
    try {
      _setLoading(true);
      final user = await _authService.signIn(email: email, password: password);
      return user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
