import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class SubAgentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Stream all Sub Agents
  Stream<QuerySnapshot> getSubAgents() {
    return _firestore
        .collection("agents")
        .where("type", isEqualTo: "Sub Agent")
        .snapshots();
  }

  /// 🔹 Stream users by agent NAME (not ID)
  Stream<QuerySnapshot> getUsersByAgentName(String agentName) {
    return _firestore
        .collection("users")
        .where("agentId", isEqualTo: agentName) // ✅ using name, not ID
        .snapshots();
  }

  /// 🔹 Map Firestore docs to UserModel list
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromDoc(doc)).toList();
  }
}
