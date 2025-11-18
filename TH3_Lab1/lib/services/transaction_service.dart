import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_transaction.dart';

class TransactionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userCollection(User user) {
    // Mỗi user: users/{uid}/transactions
    return _db.collection('users').doc(user.uid).collection('transactions');
  }

  Stream<List<AppTransaction>> streamTransactions(User user) {
    return _userCollection(
      user,
    ).orderBy('date', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppTransaction.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> addTransaction({
    required User user,
    required double amount,
    required String category,
    required String description,
    required DateTime date,
  }) async {
    await _userCollection(user).add({
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    });
  }

  Future<void> deleteTransaction({
    required User user,
    required String id,
  }) async {
    await _userCollection(user).doc(id).delete();
  }
}
