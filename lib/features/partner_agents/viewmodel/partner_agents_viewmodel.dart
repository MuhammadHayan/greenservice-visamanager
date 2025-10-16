import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:visamanager/core/services/partner_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class PartnerAgentsProvider extends ChangeNotifier {
  final PartnerAgentsService _service = PartnerAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  void selectAgent(String? agentId) {
    _selectedAgentId = agentId;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  Stream<QuerySnapshot> getPartnerAgents() {
    return _service.getPartnerAgents();
  }

  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentId == null) return const Stream.empty();
    return _service.getUsersByAgent(_selectedAgentId!);
  }

  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    final allUsers = _service.mapUsers(snapshot);
    return allUsers;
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
