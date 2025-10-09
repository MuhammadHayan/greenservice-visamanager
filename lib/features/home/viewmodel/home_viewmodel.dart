import 'package:flutter/material.dart';

class HomeProvider extends ChangeNotifier {
  String? _selectedAgentId;

  String? get selectedAgentId => _selectedAgentId;

  void selectAgent(String? agentId) {
    _selectedAgentId = agentId;
    notifyListeners();
  }
}
