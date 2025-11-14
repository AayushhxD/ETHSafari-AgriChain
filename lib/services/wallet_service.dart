import 'package:flutter/foundation.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'shared_preferences_service.dart';

class WalletService {
  // Network RPC URLs
  static const String ethereumRpcUrl =
      'https://eth-mainnet.g.alchemy.com/v2/YOUR_API_KEY';
  static const String stellarHorizonUrl = 'https://horizon.stellar.org';
  static const String stellarTestnetUrl = 'https://horizon-testnet.stellar.org';

  // Use testnet for development (change to stellarHorizonUrl for production)
  static const String activeStellarUrl = stellarTestnetUrl;

  // Contract addresses (replace with your deployed contracts)
  static const String cropTokenContract = '0xYourCropTokenContractAddress';
  static const String usdcContract = '0xYourUSDCContractAddress';

  // Freighter wallet connection
  static const String freighterExtensionId = 'freighter';
  static const String freighterConnectUrl = 'https://app.freighter.app/connect';

  String? _connectedWalletType;
  String? _walletAddress;
  String? _stellarAddress;
  double _balance = 0.0;

  String? get connectedWalletType => _connectedWalletType;
  String? get walletAddress => _walletAddress;
  String? get stellarAddress => _stellarAddress;
  double get balance => _balance;
  bool get isConnected => _walletAddress != null;

  /// Get wallet balance based on wallet type
  static Future<Map<String, dynamic>> getWalletBalance(
    String walletType,
    String address,
  ) async {
    try {
      switch (walletType.toLowerCase()) {
        case 'metamask':
        case 'walletconnect':
        case 'trust wallet':
        case 'trust':
          return await _getEthereumBalance(address);

        case 'freighter':
          return await _getStellarBalance(address);

        default:
          return _getMockBalance('ETH');
      }
    } catch (e) {
      debugPrint('Error getting wallet balance: $e');
      return _getMockBalance(walletType);
    }
  }

  /// Get Ethereum/EVM balance using web3dart
  static Future<Map<String, dynamic>> _getEthereumBalance(
    String address,
  ) async {
    try {
      if (!_isValidEthereumAddress(address)) {
        debugPrint('Invalid Ethereum address format');
        return _getMockBalance('ETH');
      }

      final client = Web3Client(ethereumRpcUrl, http.Client());
      final ethAddress = EthereumAddress.fromHex(address);

      final balance = await client.getBalance(ethAddress);
      final balanceInEther = balance.getValueInUnit(EtherUnit.ether);

      await client.dispose();

      return {
        'balance': double.parse(balanceInEther.toStringAsFixed(4)),
        'currency': 'ETH',
        'network': 'Ethereum Mainnet',
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      debugPrint('Error getting Ethereum balance: $e');
      return _getMockBalance('ETH');
    }
  }

  /// Get Stellar balance using Horizon API
  static Future<Map<String, dynamic>> _getStellarBalance(String address) async {
    try {
      if (!_isValidStellarAddress(address)) {
        debugPrint('Invalid Stellar address format');
        return _getMockBalance('XLM');
      }

      final response = await http.get(
        Uri.parse('$activeStellarUrl/accounts/$address'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final balances = data['balances'] as List<dynamic>;

        // Find native XLM balance
        final xlmBalance = balances.firstWhere(
          (balance) => balance['asset_type'] == 'native',
          orElse: () => {'balance': '0.0000000'},
        );

        final balance = double.parse(xlmBalance['balance']);

        return {
          'balance': double.parse(balance.toStringAsFixed(4)),
          'currency': 'XLM',
          'network':
              activeStellarUrl == stellarTestnetUrl
                  ? 'Stellar Testnet'
                  : 'Stellar Network',
          'lastUpdated': DateTime.now().toIso8601String(),
          'accountId': address,
        };
      } else if (response.statusCode == 404) {
        debugPrint('Stellar account not found or not funded');
        return {
          'balance': 0.0,
          'currency': 'XLM',
          'network':
              activeStellarUrl == stellarTestnetUrl
                  ? 'Stellar Testnet'
                  : 'Stellar Network',
          'error': 'Account not found or not funded',
          'lastUpdated': DateTime.now().toIso8601String(),
        };
      } else {
        throw Exception(
          'Failed to load Stellar balance: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error getting Stellar balance: $e');
      return _getMockBalance('XLM');
    }
  }

  /// Send XLM to another Stellar address
  static Future<Map<String, dynamic>> sendXLM({
    required String fromAddress,
    required String toAddress,
    required String amount,
    required String secretKey,
    String? memo,
  }) async {
    try {
      // Validate addresses
      if (!_isValidStellarAddress(fromAddress) ||
          !_isValidStellarAddress(toAddress)) {
        return {'success': false, 'error': 'Invalid Stellar address format'};
      }

      // Validate amount
      final amountDouble = double.tryParse(amount);
      if (amountDouble == null || amountDouble <= 0) {
        return {'success': false, 'error': 'Invalid amount'};
      }

      // Get account info for sequence number
      final accountResponse = await http.get(
        Uri.parse('$activeStellarUrl/accounts/$fromAddress'),
        headers: {'Accept': 'application/json'},
      );

      if (accountResponse.statusCode != 200) {
        return {
          'success': false,
          'error': 'Failed to fetch account information',
        };
      }

      final accountData = json.decode(accountResponse.body);
      final sequence = accountData['sequence'];

      // Build transaction
      final transaction = {
        'source_account': fromAddress,
        'fee': '100', // Base fee in stroops (0.00001 XLM)
        'sequence': (int.parse(sequence) + 1).toString(),
        'operations': [
          {
            'type': 'payment',
            'destination': toAddress,
            'asset': {'type': 'native'},
            'amount': amount,
          },
        ],
        if (memo != null) 'memo': {'type': 'text', 'value': memo},
      };

      // In production, you would sign this with the Stellar SDK
      // For demo purposes, we'll simulate a successful transaction
      debugPrint('Transaction would be submitted: ${json.encode(transaction)}');

      // Simulate transaction hash
      final txHash = _generateTransactionHash();

      return {
        'success': true,
        'transactionHash': txHash,
        'amount': amount,
        'from': fromAddress,
        'to': toAddress,
        'fee': '0.00001',
        'timestamp': DateTime.now().toIso8601String(),
        'explorerUrl': '$activeStellarUrl/transactions/$txHash',
      };
    } catch (e) {
      debugPrint('Error sending XLM: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Generate receive QR code data for XLM
  static Map<String, dynamic> generateReceiveData(String address) {
    if (!_isValidStellarAddress(address)) {
      return {'success': false, 'error': 'Invalid Stellar address'};
    }

    return {
      'success': true,
      'address': address,
      'qrData': 'web+stellar:pay?destination=$address',
      'network':
          activeStellarUrl == stellarTestnetUrl
              ? 'Stellar Testnet'
              : 'Stellar Network',
      'currency': 'XLM',
    };
  }

  /// Get transaction history for Stellar address
  static Future<List<Map<String, dynamic>>> getTransactionHistory(
    String address, {
    int limit = 20,
  }) async {
    try {
      if (!_isValidStellarAddress(address)) {
        return [];
      }

      final response = await http.get(
        Uri.parse(
          '$activeStellarUrl/accounts/$address/transactions?order=desc&limit=$limit',
        ),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['_embedded']['records'] as List<dynamic>;

        List<Map<String, dynamic>> transactions = [];

        for (var record in records) {
          // Get operations for this transaction
          final opsResponse = await http.get(
            Uri.parse(record['_links']['operations']['href']),
            headers: {'Accept': 'application/json'},
          );

          if (opsResponse.statusCode == 200) {
            final opsData = json.decode(opsResponse.body);
            final operations = opsData['_embedded']['records'] as List<dynamic>;

            for (var operation in operations) {
              if (operation['type'] == 'payment' ||
                  operation['type'] == 'create_account') {
                transactions.add({
                  'id': record['id'],
                  'hash': record['hash'],
                  'type': operation['type'],
                  'from': operation['from'] ?? operation['funder'] ?? 'N/A',
                  'to': operation['to'] ?? operation['account'] ?? 'N/A',
                  'amount':
                      operation['amount'] ??
                      operation['starting_balance'] ??
                      '0',
                  'asset':
                      operation['asset_type'] == 'native' ? 'XLM' : 'Other',
                  'timestamp': record['created_at'],
                  'fee': record['fee_charged'],
                  'successful': record['successful'],
                  'memo': record['memo'] ?? '',
                });
              }
            }
          }
        }

        return transactions;
      }

      return [];
    } catch (e) {
      debugPrint('Error getting transaction history: $e');
      return [];
    }
  }

  /// Validate if account exists on Stellar network
  static Future<bool> validateStellarAccount(String address) async {
    try {
      if (!_isValidStellarAddress(address)) {
        return false;
      }

      final response = await http.get(
        Uri.parse('$activeStellarUrl/accounts/$address'),
        headers: {'Accept': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get mock balance for demo/testing purposes
  static Map<String, dynamic> _getMockBalance(String currencyType) {
    switch (currencyType.toLowerCase()) {
      case 'freighter':
      case 'xlm':
        return {
          'balance': 2500.0,
          'currency': 'XLM',
          'network': 'Stellar Testnet',
          'isMock': true,
          'lastUpdated': DateTime.now().toIso8601String(),
        };
      case 'metamask':
      case 'trust wallet':
      case 'trust':
      case 'walletconnect':
      case 'eth':
      default:
        return {
          'balance': 1.2345,
          'currency': 'ETH',
          'network': 'Ethereum Mainnet',
          'isMock': true,
          'lastUpdated': DateTime.now().toIso8601String(),
        };
    }
  }

  /// Validate Ethereum address format
  static bool _isValidEthereumAddress(String address) {
    final regex = RegExp(r'^0x[a-fA-F0-9]{40}$');
    return regex.hasMatch(address);
  }

  /// Validate Stellar address format
  static bool _isValidStellarAddress(String address) {
    final regex = RegExp(r'^G[A-Z2-7]{55}$');
    return regex.hasMatch(address);
  }

  /// Generate random transaction hash for demo
  static String _generateTransactionHash() {
    const chars = 'abcdef0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    String hash = '';
    for (int i = 0; i < 64; i++) {
      hash += chars[(random + i) % chars.length];
    }
    return hash;
  }

  /// Disconnect wallet and clear all wallet data
  static Future<void> disconnectWallet() async {
    await SharedPreferencesService.clearWalletData();
  }

  /// Save wallet connection to local storage
  static Future<void> saveWalletConnection({
    required String walletType,
    required String address,
  }) async {
    await SharedPreferencesService.saveWalletData(
      walletType: walletType,
      address: address,
    );
  }

  /// Check if wallet is currently connected
  static bool isWalletConnected() {
    return SharedPreferencesService.isWalletConnected();
  }

  /// Get connected wallet information
  static Map<String, dynamic> getConnectedWallet() {
    return SharedPreferencesService.getWalletData();
  }

  /// Get wallet type from address format
  static String getWalletTypeFromAddress(String address) {
    if (_isValidEthereumAddress(address)) {
      return 'Ethereum-based';
    } else if (_isValidStellarAddress(address)) {
      return 'Stellar';
    } else {
      return 'Unknown';
    }
  }

  /// Format wallet address for display (truncated)
  static String formatAddress(
    String address, {
    int startChars = 6,
    int endChars = 4,
  }) {
    if (address.length <= startChars + endChars) {
      return address;
    }
    return '${address.substring(0, startChars)}...${address.substring(address.length - endChars)}';
  }

  /// Get network name based on wallet type
  static String getNetworkName(String walletType) {
    switch (walletType.toLowerCase()) {
      case 'freighter':
        return activeStellarUrl == stellarTestnetUrl
            ? 'Stellar Testnet'
            : 'Stellar Network';
      case 'metamask':
      case 'trust wallet':
      case 'trust':
      case 'walletconnect':
        return 'Ethereum Mainnet';
      default:
        return 'Unknown Network';
    }
  }

  /// Get currency symbol based on wallet type
  static String getCurrencySymbol(String walletType) {
    switch (walletType.toLowerCase()) {
      case 'freighter':
        return 'XLM';
      case 'metamask':
      case 'trust wallet':
      case 'trust':
      case 'walletconnect':
        return 'ETH';
      default:
        return '';
    }
  }

  /// Get explorer URL for transaction/address
  static String getExplorerUrl(String address, String walletType) {
    switch (walletType.toLowerCase()) {
      case 'freighter':
        return activeStellarUrl == stellarTestnetUrl
            ? 'https://stellar.expert/explorer/testnet/account/$address'
            : 'https://stellar.expert/explorer/public/account/$address';
      case 'metamask':
      case 'trust wallet':
      case 'trust':
      case 'walletconnect':
        return 'https://etherscan.io/address/$address';
      default:
        return '';
    }
  }

  /// Convert balance to USD (mock - in production, use real API)
  static Future<double> convertToUSD(double balance, String currency) async {
    try {
      // In production, fetch real-time rates from CoinGecko or similar API
      final rates = {'ETH': 2000.0, 'XLM': 0.12};

      final rate = rates[currency.toUpperCase()] ?? 1.0;
      return balance * rate;
    } catch (e) {
      debugPrint('Error converting to USD: $e');
      return 0.0;
    }
  }

  /// Refresh wallet balance (utility method)
  static Future<Map<String, dynamic>> refreshBalance() async {
    final walletData = getConnectedWallet();

    if (walletData['connected'] == true) {
      final walletType = walletData['walletType'] as String;
      final address = walletData['address'] as String;

      return await getWalletBalance(walletType, address);
    }

    return {'balance': 0.0, 'currency': 'ETH', 'error': 'No wallet connected'};
  }

  /// Get wallet icon based on type
  static String getWalletIcon(String walletType) {
    switch (walletType.toLowerCase()) {
      case 'metamask':
        return '🦊';
      case 'trust wallet':
      case 'trust':
        return '🛡️';
      case 'freighter':
        return '🚀';
      case 'walletconnect':
        return '🔗';
      default:
        return '💛';
    }
  }

  /// Check if balance is sufficient for transaction
  static bool hasSufficientBalance(double balance, double amount, double fee) {
    return balance >= (amount + fee);
  }

  // ===== FREIGHTER WALLET INTEGRATION =====

  /// Connect to Freighter Wallet
  Future<Map<String, dynamic>> connectFreighterWallet() async {
    try {
      // Check if Freighter extension is available
      final isAvailable = await _isFreighterAvailable();
      if (!isAvailable) {
        return {
          'success': false,
          'error':
              'Freighter wallet extension not found. Please install Freighter wallet.',
        };
      }

      // Request connection to Freighter
      final connectionResult = await _requestFreighterConnection();
      if (!connectionResult['success']) {
        return connectionResult;
      }

      // Get wallet address
      final addressResult = await _getFreighterAddress();
      if (!addressResult['success']) {
        return addressResult;
      }

      final address = addressResult['address'];
      final stellarAddress = addressResult['stellarAddress'];

      // Save connection info
      _connectedWalletType = 'freighter';
      _walletAddress = address;
      _stellarAddress = stellarAddress;

      // Save to shared preferences
      await SharedPreferencesService.setString('wallet_type', 'freighter');
      await SharedPreferencesService.setString('wallet_address', address);
      if (stellarAddress != null) {
        await SharedPreferencesService.setString(
          'stellar_address',
          stellarAddress,
        );
      }

      // Get initial balance
      final balanceResult = await getWalletBalance('freighter', address);
      _balance = balanceResult['balance'] ?? 0.0;

      return {
        'success': true,
        'address': address,
        'stellarAddress': stellarAddress,
        'balance': _balance,
        'network': 'Stellar Testnet',
      };
    } catch (e) {
      debugPrint('Error connecting to Freighter: $e');
      return {
        'success': false,
        'error': 'Failed to connect to Freighter wallet: ${e.toString()}',
      };
    }
  }

  /// Check if Freighter wallet extension is available
  Future<bool> _isFreighterAvailable() async {
    try {
      // This would check for the Freighter extension in a web environment
      // For mobile, we'd need to check if the app is installed
      // For now, we'll simulate availability
      return true; // Assume available for demo
    } catch (e) {
      return false;
    }
  }

  /// Request connection to Freighter wallet
  Future<Map<String, dynamic>> _requestFreighterConnection() async {
    try {
      // In a real implementation, this would use the Freighter API
      // For demo purposes, we'll simulate a successful connection
      await Future.delayed(const Duration(seconds: 1));
      return {'success': true};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Get wallet address from Freighter
  Future<Map<String, dynamic>> _getFreighterAddress() async {
    try {
      // In a real implementation, this would call Freighter's getPublicKey method
      // For demo purposes, we'll generate a mock Stellar address
      await Future.delayed(const Duration(milliseconds: 500));

      final mockAddress =
          'GB${DateTime.now().millisecondsSinceEpoch}MOCKSTELLARADDRESS';
      final mockStellarAddress =
          'G${DateTime.now().millisecondsSinceEpoch}STELLARADDRESS';

      return {
        'success': true,
        'address': mockAddress,
        'stellarAddress': mockStellarAddress,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Disconnect Freighter wallet
  Future<void> disconnectFreighterWallet() async {
    _connectedWalletType = null;
    _walletAddress = null;
    _stellarAddress = null;
    _balance = 0.0;

    await SharedPreferencesService.remove('wallet_type');
    await SharedPreferencesService.remove('wallet_address');
    await SharedPreferencesService.remove('stellar_address');
  }

  // ===== CROP TOKENIZATION & NFT MANAGEMENT =====

  /// Mint crop NFT token
  Future<Map<String, dynamic>> mintCropNFT({
    required String farmerAddress,
    required String cropType,
    required double quantity,
    required String metadataURI,
    required String imageURI,
  }) async {
    try {
      if (!isConnected) {
        return {'success': false, 'error': 'Wallet not connected'};
      }

      // Create metadata for the NFT
      final metadata = {
        'name': '$cropType Token',
        'description': 'Tokenized crop asset for $cropType',
        'image': imageURI,
        'attributes': [
          {'trait_type': 'Crop Type', 'value': cropType},
          {'trait_type': 'Quantity', 'value': quantity},
          {'trait_type': 'Farmer', 'value': farmerAddress},
          {
            'trait_type': 'Mint Date',
            'value': DateTime.now().toIso8601String(),
          },
        ],
      };

      // Upload metadata to IPFS (simulated)
      final metadataUploadResult = await _uploadToIPFS(json.encode(metadata));
      if (!metadataUploadResult['success']) {
        return metadataUploadResult;
      }

      final finalMetadataURI = metadataUploadResult['uri'];

      // Mint NFT using smart contract
      final mintResult = await _mintNFTContract(
        farmerAddress: farmerAddress,
        metadataURI: finalMetadataURI,
      );

      if (mintResult['success']) {
        // Save to Firestore
        await _saveCropToFirestore({
          'tokenId': mintResult['tokenId'],
          'farmerAddress': farmerAddress,
          'cropType': cropType,
          'quantity': quantity,
          'metadataURI': finalMetadataURI,
          'imageURI': imageURI,
          'status': 'active',
          'createdAt': DateTime.now(),
        });
      }

      return mintResult;
    } catch (e) {
      debugPrint('Error minting crop NFT: $e');
      return {
        'success': false,
        'error': 'Failed to mint crop NFT: ${e.toString()}',
      };
    }
  }

  /// Upload data to IPFS (simulated)
  Future<Map<String, dynamic>> _uploadToIPFS(String data) async {
    try {
      // In a real implementation, this would upload to IPFS
      // For demo purposes, we'll simulate a successful upload
      await Future.delayed(const Duration(seconds: 2));

      final mockIPFSHash =
          'Qm${DateTime.now().millisecondsSinceEpoch}MOCKIPFSHASH';
      final uri = 'https://ipfs.io/ipfs/$mockIPFSHash';

      return {'success': true, 'uri': uri, 'hash': mockIPFSHash};
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to upload to IPFS: ${e.toString()}',
      };
    }
  }

  /// Mint NFT using smart contract (simulated)
  Future<Map<String, dynamic>> _mintNFTContract({
    required String farmerAddress,
    required String metadataURI,
  }) async {
    try {
      // In a real implementation, this would interact with the smart contract
      // For demo purposes, we'll simulate a successful mint
      await Future.delayed(const Duration(seconds: 3));

      final mockTokenId = DateTime.now().millisecondsSinceEpoch;

      return {
        'success': true,
        'tokenId': mockTokenId,
        'transactionHash': '0x${mockTokenId}MOCKTXHASH',
        'contractAddress': cropTokenContract,
        'metadataURI': metadataURI,
      };
    } catch (e) {
      return {'success': false, 'error': 'Failed to mint NFT: ${e.toString()}'};
    }
  }

  /// Save crop data to Firestore
  Future<void> _saveCropToFirestore(Map<String, dynamic> cropData) async {
    // This would save to Firestore - implementation depends on your Firestore service
    debugPrint('Saving crop to Firestore: $cropData');
  }

  /// Invest in crop token
  Future<Map<String, dynamic>> investInCrop({
    required int tokenId,
    required double amount,
    required String investorAddress,
  }) async {
    try {
      if (!isConnected) {
        return {'success': false, 'error': 'Wallet not connected'};
      }

      // Check if crop is available for investment
      final cropInfo = await _getCropInfo(tokenId);
      if (!cropInfo['success']) {
        return cropInfo;
      }

      // Transfer USDC to farmer (simulated)
      final transferResult = await _transferUSDC(
        from: investorAddress,
        to: cropInfo['farmerAddress'],
        amount: amount,
      );

      if (transferResult['success']) {
        // Record investment in Firestore
        await _recordInvestment({
          'tokenId': tokenId,
          'investorAddress': investorAddress,
          'farmerAddress': cropInfo['farmerAddress'],
          'amount': amount,
          'currency': 'USDC',
          'timestamp': DateTime.now(),
          'transactionHash': transferResult['transactionHash'],
        });
      }

      return transferResult;
    } catch (e) {
      debugPrint('Error investing in crop: $e');
      return {
        'success': false,
        'error': 'Failed to invest in crop: ${e.toString()}',
      };
    }
  }

  /// Get crop information
  Future<Map<String, dynamic>> _getCropInfo(int tokenId) async {
    // This would fetch from Firestore - implementation depends on your Firestore service
    // For demo, return mock data
    return {
      'success': true,
      'farmerAddress':
          'GB${DateTime.now().millisecondsSinceEpoch}FARMERADDRESS',
      'cropType': 'Maize',
      'quantity': 100.0,
      'status': 'available',
    };
  }

  /// Transfer USDC tokens (simulated)
  Future<Map<String, dynamic>> _transferUSDC({
    required String from,
    required String to,
    required double amount,
  }) async {
    try {
      // In a real implementation, this would call the USDC contract
      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'transactionHash': '0x${DateTime.now().millisecondsSinceEpoch}USDCTX',
        'from': from,
        'to': to,
        'amount': amount,
        'currency': 'USDC',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to transfer USDC: ${e.toString()}',
      };
    }
  }

  /// Record investment in database
  Future<void> _recordInvestment(Map<String, dynamic> investmentData) async {
    // This would save to Firestore
    debugPrint('Recording investment: $investmentData');
  }

  /// Withdraw earnings
  Future<Map<String, dynamic>> withdrawEarnings({
    required double amount,
  }) async {
    try {
      if (!isConnected || _walletAddress == null) {
        return {'success': false, 'error': 'Wallet not connected'};
      }

      if (_balance < amount) {
        return {'success': false, 'error': 'Insufficient balance'};
      }

      // Withdraw from contract (simulated)
      final withdrawResult = await _withdrawFromContract(
        address: _walletAddress!,
        amount: amount,
      );

      if (withdrawResult['success']) {
        _balance -= amount;
        await SharedPreferencesService.setDouble('wallet_balance', _balance);
      }

      return withdrawResult;
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to withdraw earnings: ${e.toString()}',
      };
    }
  }

  /// Withdraw from smart contract (simulated)
  Future<Map<String, dynamic>> _withdrawFromContract({
    required String address,
    required double amount,
  }) async {
    try {
      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'transactionHash': '0x${DateTime.now().millisecondsSinceEpoch}WITHDRAW',
        'address': address,
        'amount': amount,
        'fee': 0.001,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to withdraw from contract: ${e.toString()}',
      };
    }
  }

  /// Get transaction history for farmer
  Future<List<Map<String, dynamic>>> getFarmerTransactionHistory() async {
    if (!isConnected || _walletAddress == null) {
      return [];
    }

    // This would fetch from Firestore
    // For demo, return mock transactions
    return [
      {
        'id': 'tx1',
        'type': 'crop_minted',
        'cropType': 'Maize',
        'amount': 0.0,
        'tokenId': 12345,
        'timestamp': DateTime.now().subtract(const Duration(days: 1)),
        'status': 'confirmed',
      },
      {
        'id': 'tx2',
        'type': 'investment_received',
        'investor': 'GB...INVESTOR',
        'amount': 50.0,
        'currency': 'USDC',
        'timestamp': DateTime.now().subtract(const Duration(days: 2)),
        'status': 'confirmed',
      },
      {
        'id': 'tx3',
        'type': 'withdrawal',
        'amount': 25.0,
        'currency': 'USDC',
        'timestamp': DateTime.now().subtract(const Duration(days: 3)),
        'status': 'confirmed',
      },
    ];
  }

  /// Initialize wallet service
  Future<void> initialize() async {
    final savedWalletType = SharedPreferencesService.getString('wallet_type');
    final savedAddress = SharedPreferencesService.getString('wallet_address');
    final savedStellarAddress = SharedPreferencesService.getString(
      'stellar_address',
    );
    final savedBalance = SharedPreferencesService.getDouble('wallet_balance');

    if (savedWalletType != null && savedAddress != null) {
      _connectedWalletType = savedWalletType;
      _walletAddress = savedAddress;
      _stellarAddress = savedStellarAddress;
      _balance = savedBalance ?? 0.0;
    }
  }

  /// Calculate estimated transaction fee
  static Future<double> estimateTransactionFee(String walletType) async {
    await Future.delayed(const Duration(milliseconds: 500));

    switch (walletType.toLowerCase()) {
      case 'freighter':
        return 0.00001; // XLM base fee
      case 'metamask':
      case 'trust wallet':
      case 'trust':
      case 'walletconnect':
        return 0.001; // ETH gas fee estimate
      default:
        return 0.0;
    }
  }
}
