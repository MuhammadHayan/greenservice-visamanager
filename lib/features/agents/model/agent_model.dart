import 'package:cloud_firestore/cloud_firestore.dart';

class AgentModel {
  final String id;
  final String name;
  final String type; // Partner Agent or Sub Agent
  final DateTime? createdAt;

  AgentModel({
    required this.id,
    required this.name,
    required this.type,
    this.createdAt,
  });

  /// Create AgentModel from Firestore DocumentSnapshot
  factory AgentModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AgentModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      type: data['type'] as String? ?? 'Partner Agent',
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convert AgentModel to a Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
