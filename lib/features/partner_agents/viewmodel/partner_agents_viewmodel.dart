import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:visamanager/features/partner_agents/services/partner_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class PartnerAgentsProvider extends ChangeNotifier {
  final PartnerAgentsService _service = PartnerAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  String? _selectedAgentName; // ✅ new: agent name used for filtering users
  String? get selectedAgentName => _selectedAgentName;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// 🔹 Select agent (store both id & name)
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

  /// 🔹 Stream all partner agents
  Stream<QuerySnapshot> getPartnerAgents() {
    return _service.getPartnerAgents();
  }

  /// 🔹 Stream users under a specific agent name
  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentName == null) return const Stream.empty();
    return _service.getUsersByAgentName(_selectedAgentName!);
  }

  /// 🔹 Map Firestore data to UserModel
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return _service.mapUsers(snapshot);
  }

  /// 🔹 Filter users by name or passport number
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
