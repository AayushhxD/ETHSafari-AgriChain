import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class Web3Service {
  static const String rpcUrl = 'https://polygon-rpc.com'; // Polygon Mainnet
  // For testing, use: 'https://rpc-mumbai.maticvigil.com' (Mumbai Testnet)

  static const String contractAddress =
      '0xYourContractAddress'; // Replace with your deployed contract address

  late Web3Client _client;
  late DeployedContract _contract;
  late ContractFunction _tokenizeCrop;
  late ContractFunction _buyCrop;
  late ContractFunction _getCropDetails;
  late ContractFunction _getCropOwner;
  late ContractFunction _getTotalCrops;

  // Credentials for signing transactions
  late Credentials _credentials;

  Web3Service() {
    _client = Web3Client(rpcUrl, Client());
  }

  /// Initialize the service with contract ABI and user credentials
  Future<void> initialize(String privateKey) async {
    try {
      // Load private key and create credentials
      _credentials = EthPrivateKey.fromHex(privateKey);

      // Load contract ABI from assets
      final abiString = await rootBundle.loadString('assets/contract_abi.json');
      final abiJson = jsonDecode(abiString);

      final contractAbi = ContractAbi.fromJson(
        jsonEncode(abiJson),
        'AgriChainNFT', // Your contract name
      );

      // Create deployed contract instance
      _contract = DeployedContract(
        contractAbi,
        EthereumAddress.fromHex(contractAddress),
      );

      // Initialize contract functions
      _tokenizeCrop = _contract.function('tokenizeCrop');
      _buyCrop = _contract.function('buyCrop');
      _getCropDetails = _contract.function('getCropDetails');
      _getCropOwner = _contract.function('ownerOf');
      _getTotalCrops = _contract.function('totalSupply');

      print('Web3Service initialized successfully');
    } catch (e) {
      print('Error initializing Web3Service: $e');
      rethrow;
    }
  }

  /// Get current wallet address
  Future<EthereumAddress> getWalletAddress() async {
    return await _credentials.extractAddress();
  }

  /// Get wallet balance in MATIC
  Future<String> getBalance(String address) async {
    try {
      final ethAddress = EthereumAddress.fromHex(address);
      final balance = await _client.getBalance(ethAddress);
      // Convert from Wei to MATIC (18 decimals)
      final balanceInMatic = balance.getValueInUnit(EtherUnit.ether);
      return balanceInMatic.toStringAsFixed(4);
    } catch (e) {
      print('Error getting balance: $e');
      return '0.0';
    }
  }

  /// Tokenize a crop as NFT
  /// @param cropType: Type of crop (e.g., "Maize", "Wheat")
  /// @param imageHash: IPFS hash of crop image
  /// @param price: Price in MATIC (will be converted to Wei)
  Future<String> tokenizeCrop(
    String cropType,
    String imageHash,
    double price,
  ) async {
    try {
      // Convert price from MATIC to Wei
      final priceInWei =
          EtherAmount.fromUnitAndValue(EtherUnit.ether, price).getInWei;

      // Call the tokenizeCrop function
      final transaction = Transaction.callContract(
        contract: _contract,
        function: _tokenizeCrop,
        parameters: [cropType, imageHash, priceInWei],
      );

      // Send transaction
      final txHash = await _client.sendTransaction(
        _credentials,
        transaction,
        chainId: 137, // Polygon Mainnet chain ID (use 80001 for Mumbai testnet)
        fetchChainIdFromNetworkId: false,
      );

      print('Crop tokenized! Transaction hash: $txHash');

      // Wait for transaction confirmation
      await _waitForTransaction(txHash);

      return txHash;
    } catch (e) {
      print('Error tokenizing crop: $e');
      rethrow;
    }
  }

  /// Buy a crop NFT
  /// @param tokenId: The ID of the crop token to buy
  /// @param price: Price in MATIC
  Future<String> buyCrop(int tokenId, double price) async {
    try {
      // Convert price from MATIC to Wei
      final priceInWei =
          EtherAmount.fromUnitAndValue(EtherUnit.ether, price).getInWei;

      // Call the buyCrop function with value (payment)
      final transaction = Transaction.callContract(
        contract: _contract,
        function: _buyCrop,
        parameters: [BigInt.from(tokenId)],
        value: EtherAmount.inWei(priceInWei), // Send MATIC with transaction
      );

      // Send transaction
      final txHash = await _client.sendTransaction(
        _credentials,
        transaction,
        chainId: 137, // Polygon Mainnet chain ID
        fetchChainIdFromNetworkId: false,
      );

      print('Crop purchased! Transaction hash: $txHash');

      // Wait for transaction confirmation
      await _waitForTransaction(txHash);

      return txHash;
    } catch (e) {
      print('Error buying crop: $e');
      rethrow;
    }
  }

  /// Get crop details by token ID
  Future<Map<String, dynamic>> getCropDetails(int tokenId) async {
    try {
      final result = await _client.call(
        contract: _contract,
        function: _getCropDetails,
        params: [BigInt.from(tokenId)],
      );

      // Assuming the contract returns: (string cropType, string imageHash, uint256 price, address owner)
      return {
        'cropType': result[0] as String,
        'imageHash': result[1] as String,
        'price': (result[2] as BigInt).toString(),
        'priceInMatic': EtherAmount.inWei(
          result[2] as BigInt,
        ).getValueInUnit(EtherUnit.ether),
        'owner': (result[3] as EthereumAddress).hex,
      };
    } catch (e) {
      print('Error getting crop details: $e');
      rethrow;
    }
  }

  /// Get owner of a crop token
  Future<String> getCropOwner(int tokenId) async {
    try {
      final result = await _client.call(
        contract: _contract,
        function: _getCropOwner,
        params: [BigInt.from(tokenId)],
      );

      return (result[0] as EthereumAddress).hex;
    } catch (e) {
      print('Error getting crop owner: $e');
      rethrow;
    }
  }

  /// Get total number of crops minted
  Future<int> getTotalCrops() async {
    try {
      final result = await _client.call(
        contract: _contract,
        function: _getTotalCrops,
        params: [],
      );

      return (result[0] as BigInt).toInt();
    } catch (e) {
      print('Error getting total crops: $e');
      return 0;
    }
  }

  /// Get all crops owned by an address
  Future<List<int>> getCropsByOwner(String ownerAddress) async {
    try {
      final owner = EthereumAddress.fromHex(ownerAddress);
      final totalCrops = await getTotalCrops();
      final List<int> ownedCrops = [];

      // Check each token to see if owned by the address
      for (int i = 1; i <= totalCrops; i++) {
        try {
          final cropOwner = await getCropOwner(i);
          if (cropOwner.toLowerCase() == ownerAddress.toLowerCase()) {
            ownedCrops.add(i);
          }
        } catch (e) {
          // Token might not exist, continue
          continue;
        }
      }

      return ownedCrops;
    } catch (e) {
      print('Error getting crops by owner: $e');
      return [];
    }
  }

  /// Estimate gas for tokenizing crop
  Future<BigInt> estimateGasForTokenize(
    String cropType,
    String imageHash,
    double price,
  ) async {
    try {
      final priceInWei =
          EtherAmount.fromUnitAndValue(EtherUnit.ether, price).getInWei;

      final transaction = Transaction.callContract(
        contract: _contract,
        function: _tokenizeCrop,
        parameters: [cropType, imageHash, priceInWei],
      );

      final gasEstimate = await _client.estimateGas(
        sender: await _credentials.extractAddress(),
        to: EthereumAddress.fromHex(contractAddress),
        data: transaction.data,
      );

      return gasEstimate;
    } catch (e) {
      print('Error estimating gas: $e');
      return BigInt.from(200000); // Default gas limit
    }
  }

  /// Wait for transaction to be mined
  Future<void> _waitForTransaction(String txHash) async {
    const maxAttempts = 30;
    const delayBetweenAttempts = Duration(seconds: 2);

    for (int i = 0; i < maxAttempts; i++) {
      try {
        final receipt = await _client.getTransactionReceipt(txHash);
        if (receipt != null) {
          if (receipt.status!) {
            print('Transaction confirmed successfully!');
            return;
          } else {
            throw Exception('Transaction failed');
          }
        }
      } catch (e) {
        if (i == maxAttempts - 1) {
          throw Exception('Transaction timeout');
        }
      }

      await Future.delayed(delayBetweenAttempts);
    }
  }

  /// Listen to contract events
  Stream<FilterEvent> listenToCropTokenized() {
    final event = _contract.event('CropTokenized');

    return _client
        .events(FilterOptions.events(contract: _contract, event: event))
        .asBroadcastStream();
  }

  /// Dispose the client
  void dispose() {
    _client.dispose();
  }
}
