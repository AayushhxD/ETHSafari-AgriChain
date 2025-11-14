import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'dart:math';

class BlockchainService {
  final String rpcUrl;
  final String privateKey;
  final String contractAddress;
  final String abiCode;
  late Web3Client _client;
  late DeployedContract _contract;
  late Credentials _credentials;
  late EthereumAddress _ownAddress;

  // Mock mode for development
  final bool mockMode;

  BlockchainService({
    required this.rpcUrl,
    required this.privateKey,
    required this.contractAddress,
    required this.abiCode,
    this.mockMode = true, // Default to mock mode for development
  }) {
    if (!mockMode) {
      _client = Web3Client(rpcUrl, Client());
    }
  }

  Future<void> init() async {
    if (mockMode) {
      // Mock initialization - no real blockchain connection
      return;
    }

    _credentials = EthPrivateKey.fromHex(privateKey);
    _ownAddress = await _credentials.extractAddress();
    _contract = DeployedContract(
      ContractAbi.fromJson(abiCode, 'AgriChainToken'),
      EthereumAddress.fromHex(contractAddress),
    );
  }

  Future<String> mintCropNFT({
    required String cropType,
    required double price,
    required String metadataHash,
  }) async {
    if (mockMode) {
      return _mockMintCropNFT(cropType, price, metadataHash);
    }

    final mintFunction = _contract.function('tokenizeCrop');
    final result = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: mintFunction,
        parameters: [
          cropType,
          BigInt.from((price * 1e18).toInt()),
          metadataHash,
        ],
        // You can set gasPrice and maxGas if needed, e.g.:
        // gasPrice: EtherAmount.inWei(BigInt.from(20000000000)),
        // maxGas: 200000,
      ),
    );
    return result;
  }

  Future<String> _mockMintCropNFT(
    String cropType,
    double price,
    String metadataHash,
  ) async {
    // Simulate blockchain transaction delay
    await Future.delayed(const Duration(seconds: 3));

    // Generate mock transaction hash
    final random = Random();
    final hash =
        '0x${List.generate(64, (_) => random.nextInt(16).toRadixString(16)).join()}';

    print('Mock NFT minted: $cropType, Price: $price, Hash: $hash');
    return hash;
  }

  Future<String> buyCropNFT({
    required int tokenId,
    required double price,
  }) async {
    if (mockMode) {
      return _mockBuyCropNFT(tokenId, price);
    }

    final buyFunction = _contract.function('buyCrop');
    final result = await _client.sendTransaction(
      _credentials,
      Transaction.callContract(
        contract: _contract,
        function: buyFunction,
        parameters: [BigInt.from(tokenId)],
        value: EtherAmount.inWei(BigInt.from((price * 1e18).toInt())),
        // gasPrice: EtherAmount.inWei(BigInt.from(20000000000)),
        // maxGas: 200000,
      ),
    );
    return result;
  }

  Future<String> _mockBuyCropNFT(int tokenId, double price) async {
    // Simulate blockchain transaction delay
    await Future.delayed(const Duration(seconds: 2));

    // Generate mock transaction hash
    final random = Random();
    final hash =
        '0x${List.generate(64, (_) => random.nextInt(16).toRadixString(16)).join()}';

    print('Mock NFT purchased: Token ID $tokenId, Price: $price, Hash: $hash');
    return hash;
  }

  Future<List> getCrops() async {
    if (mockMode) {
      return _mockGetCrops();
    }

    final getCropsFunction = _contract.function('getAllCrops');
    final crops = await _client.call(
      contract: _contract,
      function: getCropsFunction,
      params: [],
    );
    return crops;
  }

  List _mockGetCrops() {
    // Return mock crop data
    return [
      {
        'id': 1,
        'cropType': 'Maize',
        'price': 100.0,
        'owner': '0x1234567890abcdef',
        'metadataHash': 'QmMockHash1',
      },
      {
        'id': 2,
        'cropType': 'Rice',
        'price': 150.0,
        'owner': '0xabcdef1234567890',
        'metadataHash': 'QmMockHash2',
      },
    ];
  }

  Future<String> getWalletAddress() async {
    if (mockMode) {
      return '0x742d35Cc6634C0532925a3b844Bc454e4438f44e'; // Mock wallet address
    }

    return _ownAddress.hex;
  }

  void dispose() {
    if (!mockMode) {
      _client.dispose();
    }
  }
}
