import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visamanager/features/users/model/user_model.dart';

class UsersService {
  final CollectionReference _col = FirebaseFirestore.instance.collection(
    'users',
  );

  Future<UserModel> createUser(UserModel user) async {
    final doc = await _col.add(user.toMap());
    final snapshot = await doc.get();
    return UserModel.fromDoc(snapshot);
  }

  Future<void> updateUser(UserModel user) async {
    if (user.id.isEmpty) {
      throw Exception("User ID is required to update");
    }
    await _col.doc(user.id).update(user.toMap());
  }

  Future<void> deleteUser(String userId) async {
    await _col.doc(userId).delete();
  }

  Future<List<UserModel>> getUsersByAgent(String agentId) async {
    final snapshot = await _col.where('agentId', isEqualTo: agentId).get();
    return snapshot.docs.map((d) => UserModel.fromDoc(d)).toList();
  }

  Stream<List<UserModel>> watchUsersByAgent(String agentId) {
    return _col
        .where('agentId', isEqualTo: agentId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => UserModel.fromDoc(doc)).toList());
  }

  Stream<List<UserModel>> watchAllUsers() {
    return _col.snapshots().map(
      (snap) => snap.docs.map((doc) => UserModel.fromDoc(doc)).toList(),
    );
  }
}
