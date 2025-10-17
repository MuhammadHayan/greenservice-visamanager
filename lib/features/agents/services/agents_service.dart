import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/agents/model/agent_model.dart';

class AgentsService {
  final CollectionReference _col = FirebaseFirestore.instance.collection(
    'agents',
  );

  /// Create a new agent document
  Future<AgentModel> createAgent(AgentModel agent) async {
    final doc = await _col.add(agent.toMap());
    final snapshot = await doc.get();
    return AgentModel.fromDoc(snapshot);
  }

  /// Fetch all agents (ordered by newest first)
  Future<List<AgentModel>> getAllAgents() async {
    final snapshot = await _col.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((d) => AgentModel.fromDoc(d)).toList();
  }

  /// Stream of agents for real-time updates
  Stream<List<AgentModel>> watchAgents() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => AgentModel.fromDoc(doc)).toList(),
        );
  }

  /// Delete agent by ID
  Future<void> deleteAgent(String id) async {
    await _col.doc(id).delete();
  }

  /// Update an existing agent
  Future<void> updateAgent(String id, Map<String, dynamic> data) async {
    await _col.doc(id).update(data);
  }
}
