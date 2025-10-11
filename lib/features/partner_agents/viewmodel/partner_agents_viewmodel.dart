import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/core/services/partner_agents_service.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class PartnerAgentsProvider extends ChangeNotifier {
  final PartnerAgentsService _service = PartnerAgentsService();

  String? _selectedAgentId;
  String? get selectedAgentId => _selectedAgentId;

  /// Select an agent (used by UI)
  void selectAgent(String? agentId) {
    _selectedAgentId = agentId;
    notifyListeners();
  }

  /// Stream of all partner agents
  Stream<QuerySnapshot> getPartnerAgents() {
    return _service.getPartnerAgents();
  }

  /// Stream of users for selected agent
  Stream<QuerySnapshot> getUsersForSelectedAgent() {
    if (_selectedAgentId == null) return const Stream.empty();
    return _service.getUsersByAgent(_selectedAgentId!);
  }

  /// Convert Firestore snapshot to users
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return _service.mapUsers(snapshot);
  }
}
