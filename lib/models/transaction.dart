class TransactionModel {
  final String id;
  final String cropId;
  final String buyerId;
  final double amount;
  final String status; // 'pending', 'completed', 'failed'
  final DateTime timestamp;

  TransactionModel({
    required this.id,
    required this.cropId,
    required this.buyerId,
    required this.amount,
    required this.status,
    required this.timestamp,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      cropId: map['cropId'] ?? '',
      buyerId: map['buyerId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      timestamp: DateTime.parse(
        map['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cropId': cropId,
      'buyerId': buyerId,
      'amount': amount,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
