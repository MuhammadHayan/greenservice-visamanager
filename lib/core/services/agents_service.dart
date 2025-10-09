import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/agents/model/agent_model.dart';

class AgentsService {
  final CollectionReference _col = FirebaseFirestore.instance.collection(
    'agents',
  );

  Future<AgentModel> createAgent(String name) async {
    final doc = await _col.add({'name': name.trim()});
    final snapshot = await doc.get();
    return AgentModel.fromDoc(snapshot);
  }

  Future<List<AgentModel>> getAllAgents() async {
    final snapshot = await _col.orderBy('name').get();
    return snapshot.docs.map((d) => AgentModel.fromDoc(d)).toList();
  }

  Stream<List<AgentModel>> watchAgents() {
    return _col
        .orderBy('name')
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => AgentModel.fromDoc(doc)).toList(),
        );
  }
}
