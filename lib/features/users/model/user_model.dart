import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String fatherName;
  final String passportNumber;
  final DateTime passportExpiryDate;
  final String cnicNumber;
  final DateTime cnicExpiryDate;
  final String agentId;

  UserModel({
    required this.id,
    required this.name,
    required this.fatherName,
    required this.passportNumber,
    required this.passportExpiryDate,
    required this.cnicNumber,
    required this.cnicExpiryDate,
    required this.agentId,
  });

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      fatherName: data['fatherName'] as String? ?? '',
      passportNumber: data['passportNumber'] as String? ?? '',
      passportExpiryDate: (data['passportExpiryDate'] as Timestamp).toDate(),
      cnicNumber: data['cnicNumber'] as String? ?? '',
      cnicExpiryDate: (data['cnicExpiryDate'] as Timestamp).toDate(),
      agentId: data['agentId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'fatherName': fatherName,
      'passportNumber': passportNumber,
      'passportExpiryDate': Timestamp.fromDate(passportExpiryDate),
      'cnicNumber': cnicNumber,
      'cnicExpiryDate': Timestamp.fromDate(cnicExpiryDate),
      'agentId': agentId,
    };
  }
}
