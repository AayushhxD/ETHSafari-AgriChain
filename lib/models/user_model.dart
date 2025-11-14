class UserModel {
  final String uid;
  final String email;
  final String name;
  final String walletAddress;
  final String profileImageUrl;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.walletAddress,
    required this.profileImageUrl,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      walletAddress: map['walletAddress'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'walletAddress': walletAddress,
      'profileImageUrl': profileImageUrl,
    };
  }
}
