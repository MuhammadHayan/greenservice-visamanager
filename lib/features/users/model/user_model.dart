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

  /// ✅ Factory to build UserModel from Firestore doc
  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromMap(data, doc.id);
  }

  /// ✅ Build from Map (more reusable)
  factory UserModel.fromMap(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      name: data['name'] as String? ?? '',
      fatherName: data['fatherName'] as String? ?? '',
      passportNumber: data['passportNumber'] as String? ?? '',
      passportExpiryDate: (data['passportExpiryDate'] is Timestamp)
          ? (data['passportExpiryDate'] as Timestamp).toDate()
          : DateTime.now(),
      cnicNumber: data['cnicNumber'] as String? ?? '',
      cnicExpiryDate: (data['cnicExpiryDate'] is Timestamp)
          ? (data['cnicExpiryDate'] as Timestamp).toDate()
          : DateTime.now(),
      agentId: data['agentId'] as String? ?? '',
    );
  }

  /// ✅ Convert to Firestore-friendly map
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

  /// ✅ Handy for immutability
  UserModel copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? passportNumber,
    DateTime? passportExpiryDate,
    String? cnicNumber,
    DateTime? cnicExpiryDate,
    String? agentId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      passportNumber: passportNumber ?? this.passportNumber,
      passportExpiryDate: passportExpiryDate ?? this.passportExpiryDate,
      cnicNumber: cnicNumber ?? this.cnicNumber,
      cnicExpiryDate: cnicExpiryDate ?? this.cnicExpiryDate,
      agentId: agentId ?? this.agentId,
    );
  }
}
