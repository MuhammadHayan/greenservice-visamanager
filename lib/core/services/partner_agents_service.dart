import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class PartnerAgentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream all partner agents
  Stream<QuerySnapshot> getPartnerAgents() {
    return _firestore
        .collection("agents")
        .where("type", isEqualTo: "Partner Agent")
        .snapshots();
  }

  /// Stream users under a specific agent
  Stream<QuerySnapshot> getUsersByAgent(String agentId) {
    return _firestore
        .collection("users")
        .where("agentId", isEqualTo: agentId)
        .snapshots();
  }

  /// Convert Firestore docs to a list of UserModel
  List<UserModel> mapUsers(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromDoc(doc)).toList();
  }
}
