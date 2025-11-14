import 'package:hive/hive.dart';
import '../models/user.dart';
import '../models/farmer_crop_model.dart';
import '../models/transaction.dart';

class HiveService {
  static const String usersBox = 'users';
  static const String cropsBox = 'crops';
  static const String transactionsBox = 'transactions';
  static const String currentUserKey = 'currentUser';

  static Future<void> init() async {
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(CropAdapter());
    Hive.registerAdapter(TransactionAdapter());
  }

  // User operations
  static Future<void> saveUser(UserModel user) async {
    final box = await Hive.openBox(usersBox);
    await box.put(user.id, user);
  }

  static Future<UserModel?> getUser(String id) async {
    final box = await Hive.openBox(usersBox);
    return box.get(id);
  }

  static Future<List<UserModel>> getAllUsers() async {
    final box = await Hive.openBox(usersBox);
    return box.values.cast<UserModel>().toList();
  }

  static Future<void> saveCurrentUser(UserModel user) async {
    final box = await Hive.openBox('settings');
    await box.put(currentUserKey, user.id);
  }

  static Future<UserModel?> getCurrentUser() async {
    final settingsBox = await Hive.openBox('settings');
    final userId = settingsBox.get(currentUserKey) as String?;
    if (userId != null) {
      return await getUser(userId);
    }
    return null;
  }

  static Future<void> logout() async {
    final box = await Hive.openBox('settings');
    await box.delete(currentUserKey);
  }

  // Crop operations
  static Future<void> saveCrop(CropModel crop) async {
    final box = await Hive.openBox(cropsBox);
    await box.put(crop.id, crop);
  }

  static Future<CropModel?> getCrop(String id) async {
    final box = await Hive.openBox(cropsBox);
    return box.get(id);
  }

  static Future<List<CropModel>> getAllCrops() async {
    final box = await Hive.openBox(cropsBox);
    return box.values.cast<CropModel>().toList();
  }

  static Future<List<CropModel>> getCropsByFarmer(String farmerId) async {
    final box = await Hive.openBox(cropsBox);
    return box.values
        .cast<CropModel>()
        .where((crop) => crop.farmerId == farmerId)
        .toList();
  }

  static Future<void> deleteCrop(String id) async {
    final box = await Hive.openBox(cropsBox);
    await box.delete(id);
  }

  // Transaction operations
  static Future<void> saveTransaction(TransactionModel transaction) async {
    final box = await Hive.openBox(transactionsBox);
    await box.put(transaction.id, transaction);
  }

  static Future<List<TransactionModel>> getAllTransactions() async {
    final box = await Hive.openBox(transactionsBox);
    return box.values.cast<TransactionModel>().toList();
  }

  static Future<List<TransactionModel>> getTransactionsByBuyer(
    String buyerId,
  ) async {
    final box = await Hive.openBox(transactionsBox);
    return box.values
        .cast<TransactionModel>()
        .where((transaction) => transaction.buyerId == buyerId)
        .toList();
  }

  // Initialize with dummy data
  static Future<void> initializeDummyData() async {
    // Check if data already exists
    final users = await getAllUsers();
    if (users.isNotEmpty) return;

    // Create dummy users
    final farmer = UserModel(
      id: 'farmer_1',
      name: 'Ayush Farmer',
      email: 'ayush@farmer.com',
      role: 'farmer',
      walletAddress: '0x1234567890abcdef',
    );

    final investor = UserModel(
      id: 'investor_1',
      name: 'John Investor',
      email: 'john@investor.com',
      role: 'investor',
      walletAddress: '0xabcdef1234567890',
    );

    final admin = UserModel(
      id: 'admin_1',
      name: 'Admin User',
      email: 'admin@agrichain.com',
      role: 'admin',
    );

    await saveUser(farmer);
    await saveUser(investor);
    await saveUser(admin);

    // Create dummy crops
    final crop1 = CropModel(
      id: 'crop_1',
      name: 'Maize',
      area: 2.5,
      predictedYield: 85.0,
      roi: 120.0,
      nftId: 'nft_123',
      farmerId: farmer.id,
      imageUrl: 'https://example.com/maize.jpg',
      createdAt: DateTime.now(),
    );

    final crop2 = CropModel(
      id: 'crop_2',
      name: 'Rice',
      area: 1.8,
      predictedYield: 92.0,
      roi: 135.0,
      nftId: 'nft_456',
      farmerId: farmer.id,
      imageUrl: 'https://example.com/rice.jpg',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    );

    await saveCrop(crop1);
    await saveCrop(crop2);

    // Create dummy transactions
    final transaction = TransactionModel(
      id: 'tx_1',
      cropId: crop1.id,
      buyerId: investor.id,
      amount: 500.0,
      status: 'completed',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
    );

    await saveTransaction(transaction);
  }
}

// Hive adapters
class UserAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    return UserModel.fromMap(reader.readMap().cast<String, dynamic>());
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer.writeMap(obj.toMap());
  }
}

class CropAdapter extends TypeAdapter<CropModel> {
  @override
  final int typeId = 1;

  @override
  CropModel read(BinaryReader reader) {
    return CropModel.fromMap(reader.readMap().cast<String, dynamic>());
  }

  @override
  void write(BinaryWriter writer, CropModel obj) {
    writer.writeMap(obj.toMap());
  }
}

class TransactionAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 2;

  @override
  TransactionModel read(BinaryReader reader) {
    return TransactionModel.fromMap(reader.readMap().cast<String, dynamic>());
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeMap(obj.toMap());
  }
}
