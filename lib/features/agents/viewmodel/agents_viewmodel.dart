import 'package:flutter/foundation.dart';
import 'package:visamanager/features/agents/services/agents_service.dart';
import 'package:visamanager/features/agents/model/agent_model.dart';

class AgentsViewModel extends ChangeNotifier {
  final AgentsService _service = AgentsService();

  List<AgentModel> _agents = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<AgentModel> get agents => _filteredAgents;
  bool get isLoading => _isLoading;

  List<AgentModel> get _filteredAgents {
    if (_searchQuery.isEmpty) return _agents;
    final query = _searchQuery.toLowerCase();
    return _agents.where((a) {
      return a.name.toLowerCase().contains(query) ||
          a.type.toLowerCase().contains(query);
    }).toList();
  }

  AgentsViewModel() {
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

  Future<void> fetchAgents() async {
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

  void updateSearchQuery(String value) {
    _searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  Future<void> addAgent(String name, {String? agentType}) async {
    if (name.trim().isEmpty) return;
    _setLoading(true);
    try {
      final newAgent = AgentModel(
        id: '',
        name: name.trim(),
        type: agentType ?? 'Partner Agent',
        createdAt: DateTime.now(),
      );
      await _service.createAgent(newAgent);
    } catch (e) {
      if (kDebugMode) print('Error adding agent: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteAgent(String id) async {
    try {
      await _service.deleteAgent(id);
    } catch (e) {
      if (kDebugMode) print('Error deleting agent: $e');
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
