import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InvestmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collections
  static const String investmentsCollection = 'investments';
  static const String marketplaceCollection = 'marketplace';
  static const String cropsCollection = 'crops';

  // Investment status
  static const String statusActive = 'active';
  static const String statusCompleted = 'completed';
  static const String statusPending = 'pending';

  // Crop status
  static const String cropStatusPlanted = 'planted';
  static const String cropStatusVerified = 'verified';
  static const String cropStatusTokenized = 'tokenized';
  static const String cropStatusSold = 'sold';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  // Create investment
  Future<String> createInvestment({
    required String cropId,
    required String farmerId,
    required double amount,
    required int tokenCount,
    required double expectedROI,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final investmentData = {
        'investorId': user.uid,
        'cropId': cropId,
        'farmerId': farmerId,
        'amount': amount,
        'tokenCount': tokenCount,
        'expectedROI': expectedROI,
        'status': statusPending,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'returns': 0.0,
        'payoutStatus': 'pending',
      };

      final docRef = await _firestore
          .collection(investmentsCollection)
          .add(investmentData);
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create investment: $e');
    }
  }

  // Get investor's investments
  Stream<QuerySnapshot> getInvestorInvestments(String investorId) {
    return _firestore
        .collection(investmentsCollection)
        .where('investorId', isEqualTo: investorId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Get all investments (for admin)
  Stream<QuerySnapshot> getAllInvestments() {
    return _firestore
        .collection(investmentsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Update investment status
  Future<void> updateInvestmentStatus(
    String investmentId,
    String status,
  ) async {
    try {
      await _firestore
          .collection(investmentsCollection)
          .doc(investmentId)
          .update({
            'status': status,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      throw Exception('Failed to update investment status: $e');
    }
  }

  // Update payout status
  Future<void> updatePayoutStatus(
    String investmentId,
    String payoutStatus,
    double returns,
  ) async {
    try {
      await _firestore
          .collection(investmentsCollection)
          .doc(investmentId)
          .update({
            'payoutStatus': payoutStatus,
            'returns': returns,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      throw Exception('Failed to update payout status: $e');
    }
  }

  // Get marketplace crops
  Stream<QuerySnapshot> getMarketplaceCrops() {
    return _firestore
        .collection(marketplaceCollection)
        .where('status', isEqualTo: 'available')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Add crop to marketplace
  Future<String> addCropToMarketplace({
    required String cropId,
    required String farmerId,
    required String cropName,
    required String farmerName,
    required double investmentGoal,
    required double expectedROI,
    required String description,
    required String location,
    required int estimatedHarvestDays,
  }) async {
    try {
      final marketplaceData = {
        'cropId': cropId,
        'farmerId': farmerId,
        'cropName': cropName,
        'farmerName': farmerName,
        'investmentGoal': investmentGoal,
        'currentInvestment': 0.0,
        'expectedROI': expectedROI,
        'description': description,
        'location': location,
        'estimatedHarvestDays': estimatedHarvestDays,
        'status': 'available',
        'tokenId': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore
          .collection(marketplaceCollection)
          .add(marketplaceData);
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add crop to marketplace: $e');
    }
  }

  // Update crop status
  Future<void> updateCropStatus(String cropId, String status) async {
    try {
      await _firestore.collection(cropsCollection).doc(cropId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update crop status: $e');
    }
  }

  // Get crop by ID
  Future<DocumentSnapshot> getCropById(String cropId) async {
    try {
      return await _firestore.collection(cropsCollection).doc(cropId).get();
    } catch (e) {
      throw Exception('Failed to get crop: $e');
    }
  }

  // Get marketplace item by ID
  Future<DocumentSnapshot> getMarketplaceItemById(String itemId) async {
    try {
      return await _firestore
          .collection(marketplaceCollection)
          .doc(itemId)
          .get();
    } catch (e) {
      throw Exception('Failed to get marketplace item: $e');
    }
  }

  // Update marketplace investment
  Future<void> updateMarketplaceInvestment(
    String itemId,
    double newInvestment,
  ) async {
    try {
      await _firestore.collection(marketplaceCollection).doc(itemId).update({
        'currentInvestment': newInvestment,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update marketplace investment: $e');
    }
  }

  // Get investment statistics for investor
  Future<Map<String, dynamic>> getInvestorStats(String investorId) async {
    try {
      final investments =
          await _firestore
              .collection(investmentsCollection)
              .where('investorId', isEqualTo: investorId)
              .get();

      double totalInvested = 0;
      int activeInvestments = 0;
      double totalReturns = 0;

      for (var doc in investments.docs) {
        final data = doc.data();
        totalInvested += (data['amount'] as num).toDouble();
        totalReturns += (data['returns'] as num).toDouble();

        if (data['status'] == statusActive) {
          activeInvestments++;
        }
      }

      return {
        'totalInvested': totalInvested,
        'activeInvestments': activeInvestments,
        'totalReturns': totalReturns,
        'totalInvestments': investments.docs.length,
      };
    } catch (e) {
      throw Exception('Failed to get investor stats: $e');
    }
  }

  // Get admin statistics
  Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final users = await _firestore.collection('users').get();
      final crops = await _firestore.collection(cropsCollection).get();
      final investments =
          await _firestore.collection(investmentsCollection).get();

      int totalFarmers = 0;
      int totalInvestors = 0;
      int totalCrops = crops.docs.length;
      int totalInvestments = investments.docs.length;
      double totalRevenue = 0;

      for (var user in users.docs) {
        final role = user.data()['role'];
        if (role == 'farmer') totalFarmers++;
        if (role == 'investor') totalInvestors++;
      }

      for (var investment in investments.docs) {
        totalRevenue += (investment.data()['amount'] as num).toDouble();
      }

      return {
        'totalFarmers': totalFarmers,
        'totalInvestors': totalInvestors,
        'totalCrops': totalCrops,
        'totalInvestments': totalInvestments,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      throw Exception('Failed to get admin stats: $e');
    }
  }
}
