import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/services/sub_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class SubAgentsProvider extends ChangeNotifier {
  final SubAgentsService _service = SubAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// ✅ Update search query (called by the search bar)
  void updateSearchQuery(String value) {
    _searchQuery = value.trim();
    notifyListeners();
  }

  /// ✅ Select an agent (used by UI)
  void selectAgent(String? agentId) {
    _selectedAgentId = agentId;
    notifyListeners();
  }

  /// ✅ Stream of all sub agents
  Stream<QuerySnapshot> getSubAgents() {
    return _service.getSubAgents();
  }

  /// ✅ Stream of users for the selected sub agent
  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentId == null) return const Stream.empty();
    return _service.getUsersByAgent(_selectedAgentId!);
  }

  /// ✅ Convert Firestore snapshot to user model list
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return _service.mapUsers(snapshot);
  }

  /// ✅ Filter users based on current search query
  List<UserModel> filterUsers(List<UserModel> users) {
    if (_searchQuery.isEmpty) return users;
    final query = _searchQuery.toLowerCase();
    return users.where((user) {
      final nameMatch = user.name.toLowerCase().contains(query);
      final passportMatch = user.passportNumber.toLowerCase().contains(query);
      return nameMatch || passportMatch;
    }).toList();
  }
}
