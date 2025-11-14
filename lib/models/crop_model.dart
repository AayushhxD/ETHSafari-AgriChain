class CropModel {
  final String id;
  final String cropType;
  final String imageUrl;
  final double price;
  final String owner;
  final String metadataHash;
  final double aiQualityRating;

  CropModel({
    required this.id,
    required this.cropType,
    required this.imageUrl,
    required this.price,
    required this.owner,
    required this.metadataHash,
    required this.aiQualityRating,
  });

  factory CropModel.fromMap(Map<String, dynamic> map) {
    return CropModel(
      id: map['id'] ?? '',
      cropType: map['cropType'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      owner: map['owner'] ?? '',
      metadataHash: map['metadataHash'] ?? '',
      aiQualityRating: (map['aiQualityRating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cropType': cropType,
      'imageUrl': imageUrl,
      'price': price,
      'owner': owner,
      'metadataHash': metadataHash,
      'aiQualityRating': aiQualityRating,
    };
  }
}
