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
  final String phone;
  final double paidFee;
  final double remainingFee;
  final String passportStatus;
  final String country;
  final String caseStatus; // ✅ NEW FIELD
  final DateTime caseStatusDate; // ✅ NEW FIELD

  UserModel({
    required this.id,
    required this.name,
    required this.fatherName,
    required this.passportNumber,
    required this.passportExpiryDate,
    required this.cnicNumber,
    required this.cnicExpiryDate,
    required this.agentId,
    required this.phone,
    required this.paidFee,
    required this.remainingFee,
    required this.passportStatus,
    required this.country,
    required this.caseStatus,
    required this.caseStatusDate,
  });

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromMap(data, doc.id);
  }

  factory UserModel.fromMap(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      name: data['name'] ?? '',
      fatherName: data['fatherName'] ?? '',
      passportNumber: data['passportNumber'] ?? '',
      passportExpiryDate: (data['passportExpiryDate'] is Timestamp)
          ? (data['passportExpiryDate'] as Timestamp).toDate()
          : DateTime.now(),
      cnicNumber: data['cnicNumber'] ?? '',
      cnicExpiryDate: (data['cnicExpiryDate'] is Timestamp)
          ? (data['cnicExpiryDate'] as Timestamp).toDate()
          : DateTime.now(),
      agentId: data['agentId'] ?? '',
      phone: data['phone'] ?? '',
      paidFee: (data['paidFee'] ?? 0).toDouble(),
      remainingFee: (data['remainingFee'] ?? 0).toDouble(),
      passportStatus: data['passportStatus'] ?? '',
      country: data['country'] ?? '',
      caseStatus: data['caseStatus'] ?? '', // ✅
      caseStatusDate: (data['caseStatusDate'] is Timestamp)
          ? (data['caseStatusDate'] as Timestamp).toDate()
          : DateTime.now(), // ✅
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
      'phone': phone,
      'paidFee': paidFee,
      'remainingFee': remainingFee,
      'passportStatus': passportStatus,
      'country': country,
      'caseStatus': caseStatus, // ✅
      'caseStatusDate': Timestamp.fromDate(caseStatusDate), // ✅
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? passportNumber,
    DateTime? passportExpiryDate,
    String? cnicNumber,
    DateTime? cnicExpiryDate,
    String? agentId,
    String? phone,
    double? paidFee,
    double? remainingFee,
    String? passportStatus,
    String? country,
    String? caseStatus, // ✅
    DateTime? caseStatusDate, // ✅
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
      phone: phone ?? this.phone,
      paidFee: paidFee ?? this.paidFee,
      remainingFee: remainingFee ?? this.remainingFee,
      passportStatus: passportStatus ?? this.passportStatus,
      country: country ?? this.country,
      caseStatus: caseStatus ?? this.caseStatus, // ✅
      caseStatusDate: caseStatusDate ?? this.caseStatusDate, // ✅
    );
  }
}
