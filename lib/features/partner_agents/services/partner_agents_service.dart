import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class PartnerAgentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔹 Stream all partner agents
  Stream<QuerySnapshot> getPartnerAgents() {
    return _firestore
        .collection("agents")
        .where("type", isEqualTo: "Partner Agent")
        .snapshots();
  }

  /// 🔹 Stream users by AGENT NAME (since you now save names instead of IDs)
  Stream<QuerySnapshot> getUsersByAgentName(String agentName) {
    return _firestore
        .collection("users")
        .where("agentId", isEqualTo: agentName) // ✅ uses name now
        .snapshots();
  }

  /// 🔹 Map Firestore docs to list of UserModel
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromDoc(doc)).toList();
  }
}
