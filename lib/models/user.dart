class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'farmer', 'investor', 'admin'
  final String? walletAddress;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.walletAddress,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'farmer',
      walletAddress: map['walletAddress'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'walletAddress': walletAddress,
    };
  }
}
