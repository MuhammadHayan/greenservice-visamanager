import 'package:flutter/foundation.dart';
import 'package:visamanager/features/users/services/users_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class UsersViewModel extends ChangeNotifier {
  final UsersService _service = UsersService();

  List<UserModel> _users = [];
  bool _isLoading = false;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;

  /// Load all users once
  Future<void> loadAllUsers() async {
    _setLoading(true);
    try {
      final snapshot = await _service.watchAllUsers().first;
      _users = snapshot;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Watch users by agent (returns a stream subscription from UI if needed)
  Stream<List<UserModel>> watchUsersByAgent(String agentId) {
    return _service.watchUsersByAgent(agentId);
  }

  Future<void> addUser(UserModel user) async {
    _setLoading(true);
    try {
      await _service.createUser(user);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateUser(UserModel user) async {
    _setLoading(true);
    try {
      await _service.updateUser(user);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteUser(String userId) async {
    _setLoading(true);
    try {
      await _service.deleteUser(userId);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
