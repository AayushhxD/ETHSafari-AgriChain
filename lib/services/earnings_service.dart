import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class EarningsService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new earning/transaction
  static Future<String> addEarning({
    required String farmerId,
    required double amount,
    required String description,
    String? cropId,
    String? transactionHash,
  }) async {
    try {
      final docRef = await _firestore.collection('earnings').add({
        'farmerId': farmerId,
        'amount': amount,
        'description': description,
        'cropId': cropId,
        'transactionHash': transactionHash,
        'status': 'Completed',
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Earning added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding earning: $e');
      rethrow;
    }
  }

  /// Get earnings by farmer ID
  static Stream<QuerySnapshot> getEarningsByFarmerId(String farmerId) {
    return _firestore
        .collection('earnings')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get total earnings for a farmer
  static Future<Map<String, dynamic>> getEarningsStatistics(
    String farmerId,
  ) async {
    try {
      final snapshot =
          await _firestore
              .collection('earnings')
              .where('farmerId', isEqualTo: farmerId)
              .get();

      double totalEarnings = 0.0;
      int transactionCount = snapshot.docs.length;
      double highestTransaction = 0.0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final amount = (data['amount'] ?? 0.0).toDouble();
        totalEarnings += amount;
        if (amount > highestTransaction) {
          highestTransaction = amount;
        }
      }

      return {
        'totalEarnings': totalEarnings,
        'transactionCount': transactionCount,
        'highestTransaction': highestTransaction,
        'averageTransaction':
            transactionCount > 0 ? totalEarnings / transactionCount : 0.0,
      };
    } catch (e) {
      debugPrint('Error fetching earnings statistics: $e');
      return {
        'totalEarnings': 0.0,
        'transactionCount': 0,
        'highestTransaction': 0.0,
        'averageTransaction': 0.0,
      };
    }
  }

  /// Delete an earning record
  static Future<void> deleteEarning(String earningId) async {
    try {
      await _firestore.collection('earnings').doc(earningId).delete();
      debugPrint('Earning deleted successfully');
    } catch (e) {
      debugPrint('Error deleting earning: $e');
      rethrow;
    }
  }
}
