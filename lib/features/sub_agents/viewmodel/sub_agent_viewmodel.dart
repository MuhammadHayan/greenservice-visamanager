import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/sub_agents/services/sub_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class SubAgentsProvider extends ChangeNotifier {
  final SubAgentsService _service = SubAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  String? _selectedAgentName; // ✅ agent name for querying users
  String? get selectedAgentName => _selectedAgentName;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// 🔹 Select agent (store both ID & Name)
  void selectAgent(String? agentId, String? agentName) {
    _selectedAgentId = agentId;
    _selectedAgentName = agentName;
    notifyListeners();
  }

  /// 🔹 Update search query
  void updateSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  /// 🔹 Get all Sub Agents
  Stream<QuerySnapshot> getSubAgents() {
    return _service.getSubAgents();
  }

  /// 🔹 Get users under selected agent (by name)
  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentName == null) return const Stream.empty();
    return _service.getUsersByAgentName(_selectedAgentName!);
  }

  /// 🔹 Convert Firestore snapshot to UserModel list
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return _service.mapUsers(snapshot);
  }

  /// 🔹 Filter users (search by name or passport)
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
