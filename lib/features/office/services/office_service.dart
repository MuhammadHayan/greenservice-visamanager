import 'package:cloud_firestore/cloud_firestore.dart';

class OfficeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream all users where agentId == "Office"
  Stream<QuerySnapshot> getOfficeUsers() {
    return _firestore
        .collection('users')
        .where('agentId', isEqualTo: 'Office')
        // Removed orderBy to prevent disappearing bug
        .snapshots(includeMetadataChanges: true);
  }
}
