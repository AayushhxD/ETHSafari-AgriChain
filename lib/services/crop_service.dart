import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CropService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new crop to Firestore
  static Future<String> addCrop({
    required String farmerId,
    required String cropName,
    required String landSize,
    required String expectedYield,
    required String location,
    required DateTime plantingDate,
    required DateTime harvestDate,
    String status = 'Planted',
  }) async {
    try {
      final docRef = await _firestore.collection('crops').add({
        'farmerId': farmerId,
        'cropName': cropName,
        'landSize': landSize,
        'expectedYield': expectedYield,
        'location': location,
        'plantingDate': Timestamp.fromDate(plantingDate),
        'harvestDate': Timestamp.fromDate(harvestDate),
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Crop added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding crop: $e');
      rethrow;
    }
  }

  /// Update crop status
  static Future<void> updateCropStatus(String cropId, String status) async {
    try {
      await _firestore.collection('crops').doc(cropId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('Crop status updated to: $status');
    } catch (e) {
      debugPrint('Error updating crop status: $e');
      rethrow;
    }
  }

  /// Delete a crop
  static Future<void> deleteCrop(String cropId) async {
    try {
      await _firestore.collection('crops').doc(cropId).delete();
      debugPrint('Crop deleted successfully');
    } catch (e) {
      debugPrint('Error deleting crop: $e');
      rethrow;
    }
  }

  /// Get crops by farmer ID
  static Stream<QuerySnapshot> getCropsByFarmerId(String farmerId) {
    return _firestore
        .collection('crops')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get single crop by ID
  static Future<DocumentSnapshot> getCropById(String cropId) async {
    try {
      return await _firestore.collection('crops').doc(cropId).get();
    } catch (e) {
      debugPrint('Error fetching crop: $e');
      rethrow;
    }
  }

  /// Get crop statistics for a farmer
  static Future<Map<String, dynamic>> getCropStatistics(String farmerId) async {
    try {
      final snapshot =
          await _firestore
              .collection('crops')
              .where('farmerId', isEqualTo: farmerId)
              .get();

      int totalCrops = snapshot.docs.length;
      int plantedCount = 0;
      int growingCount = 0;
      int harvestedCount = 0;
      int tokenizedCount = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? '';

        switch (status) {
          case 'planted':
            plantedCount++;
            break;
          case 'growing':
            growingCount++;
            break;
          case 'harvested':
            harvestedCount++;
            break;
          case 'tokenized':
            tokenizedCount++;
            break;
        }
      }

      return {
        'totalCrops': totalCrops,
        'planted': plantedCount,
        'growing': growingCount,
        'harvested': harvestedCount,
        'tokenized': tokenizedCount,
      };
    } catch (e) {
      debugPrint('Error fetching crop statistics: $e');
      return {
        'totalCrops': 0,
        'planted': 0,
        'growing': 0,
        'harvested': 0,
        'tokenized': 0,
      };
    }
  }
}
