import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:visamanager/features/office/services/office_service.dart';

class OfficeViewModel extends ChangeNotifier {
  final OfficeService _service = OfficeService();
  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  void updateSearchQuery(String value) {
    _searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  Stream<QuerySnapshot> get officeUsers => _service.getOfficeUsers();

  List<QueryDocumentSnapshot> filterUsers(QuerySnapshot snapshot) {
    if (_searchQuery.isEmpty) return snapshot.docs;

    return snapshot.docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '').toString().toLowerCase();
      final passport = (data['passportNumber'] ?? '').toString().toLowerCase();
      return name.contains(_searchQuery) || passport.contains(_searchQuery);
    }).toList();
  }
}
