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

  /// Add a new agent
  Future<void> addAgent(String name, {String? agentType}) async {
    if (name.trim().isEmpty) return;
    _setLoading(true);

    try {
      final newAgent = AgentModel(
        id: '', // Firestore will auto-generate
        name: name.trim(),
        type: agentType ?? 'Partner Agent',
        createdAt: DateTime.now(),
      );

      await _service.createAgent(newAgent);
      // Stream listener auto-refreshes the agent list
    } catch (e) {
      if (kDebugMode) {
        print('Error adding agent: $e');
      }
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
