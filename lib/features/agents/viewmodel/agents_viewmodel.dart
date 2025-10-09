import 'package:flutter/foundation.dart';
import 'package:visamanager/core/services/agents_service.dart';
import 'package:visamanager/features/agents/model/agent_model.dart';

class AgentsViewModel extends ChangeNotifier {
  final AgentsService _service = AgentsService();

  List<AgentModel> _agents = [];
  bool _isLoading = false;

  List<AgentModel> get agents => _agents;
  bool get isLoading => _isLoading;

  AgentsViewModel() {
    _listenAgents();
  }

  void _listenAgents() {
    _service.watchAgents().listen((list) {
      _agents = list;
      notifyListeners();
    });
  }

  Future<void> addAgent(String name) async {
    if (name.trim().isEmpty) return;
    _setLoading(true);
    try {
      await _service.createAgent(name);
      // _listenAgents stream will update list automatically
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
