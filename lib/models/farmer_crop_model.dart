class CropModel {
  final String id;
  final String name;
  final double area; // in hectares
  final double predictedYield; // predicted yield percentage
  final double roi; // return on investment percentage
  final String? nftId;
  final String farmerId;
  final String? imageUrl;
  final DateTime createdAt;

  CropModel({
    required this.id,
    required this.name,
    required this.area,
    required this.predictedYield,
    required this.roi,
    this.nftId,
    required this.farmerId,
    this.imageUrl,
    required this.createdAt,
  });

  factory CropModel.fromMap(Map<String, dynamic> map) {
    return CropModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      area: (map['area'] ?? 0).toDouble(),
      predictedYield: (map['predictedYield'] ?? 0).toDouble(),
      roi: (map['roi'] ?? 0).toDouble(),
      nftId: map['nftId'],
      farmerId: map['farmerId'] ?? '',
      imageUrl: map['imageUrl'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'area': area,
      'predictedYield': predictedYield,
      'roi': roi,
      'nftId': nftId,
      'farmerId': farmerId,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
