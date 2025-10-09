import 'package:cloud_firestore/cloud_firestore.dart';

class AgentModel {
  final String id;
  final String name;

  AgentModel({required this.id, required this.name});

  factory AgentModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AgentModel(id: doc.id, name: data['name'] as String? ?? '');
  }

  Map<String, dynamic> toMap() {
    return {'name': name};
  }
}
