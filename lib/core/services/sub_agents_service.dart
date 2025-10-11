import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class SubAgentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream all sub agents
  Stream<QuerySnapshot> getSubAgents() {
    return _firestore
        .collection("agents")
        .where("type", isEqualTo: "Sub Agent")
        .snapshots();
  }

  /// Stream users under a specific sub agent
  Stream<QuerySnapshot> getUsersByAgent(String agentId) {
    return _firestore
        .collection("users")
        .where("agentId", isEqualTo: agentId)
        .snapshots();
  }

  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromDoc(doc)).toList();
  }
}
