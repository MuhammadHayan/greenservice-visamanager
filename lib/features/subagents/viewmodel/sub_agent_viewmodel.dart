import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/services/sub_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class SubAgentsProvider extends ChangeNotifier {
  final SubAgentsService _service = SubAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  /// Select an agent (used by UI)
  void selectAgent(String? agentId) {
    _selectedAgentId = agentId;
    notifyListeners();
  }

  /// Stream of all sub agents
  Stream<QuerySnapshot> getSubAgents() {
    return _service.getSubAgents();
  }

  /// Stream of users for selected agent
  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentId == null) return const Stream.empty();
    return _service.getUsersByAgent(_selectedAgentId!);
  }

  /// Convert Firestore snapshot to list of users
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return _service.mapUsers(snapshot);
  }
}
