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
    // Real-time listener for automatic updates
    _listenAgents();
  }

  void _listenAgents() {
    _service.watchAgents().listen(
      (list) {
        _agents = list;
        notifyListeners();
      },
      onError: (err) {
        if (kDebugMode) print('Agents listen error: $err');
      },
    );
  }

  /// One-time fetch (useful when a screen wants to ensure data is loaded)
  Future<void> fetchAgents() async {
    // avoid fetching if we already have agents or a fetch is in progress
    if (_agents.isNotEmpty || _isLoading) return;

    _setLoading(true);
    try {
      final list = await _service.getAllAgents();
      _agents = list;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error fetching agents: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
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
      // Stream listener (_listenAgents) will update the list automatically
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
