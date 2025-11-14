import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';

class IPFSService {
  // Choose your preferred IPFS provider
  static const String _provider =
      'web3storage'; // 'web3storage', 'pinata', or 'nftstorage'

  // API Keys - Get these from the respective platforms
  static const String _web3StorageToken =
      'YOUR_WEB3_STORAGE_API_TOKEN'; // Get from https://web3.storage
  static const String _pinataApiKey =
      'YOUR_PINATA_API_KEY'; // Get from https://pinata.cloud
  static const String _pinataSecretKey = 'YOUR_PINATA_SECRET_KEY';
  static const String _nftStorageToken =
      'YOUR_NFT_STORAGE_API_TOKEN'; // Get from https://nft.storage

  // API URLs
  static const String _web3StorageUrl = 'https://api.web3.storage/upload';
  static const String _pinataUrl =
      'https://api.pinata.cloud/pinning/pinFileToIPFS';
  static const String _nftStorageUrl = 'https://api.nft.storage/upload';

  /// Upload an image file to IPFS
  /// Returns the IPFS hash (CID)
  static Future<String> uploadImage(String imagePath) async {
    try {
      final file = File(imagePath);

      if (!await file.exists()) {
        throw Exception('File does not exist: $imagePath');
      }

      // Validate file is an image
      final mimeType = lookupMimeType(imagePath);
      if (mimeType == null || !mimeType.startsWith('image/')) {
        throw Exception('File is not a valid image');
      }

      print('Uploading image to IPFS via $_provider...');
      print('File size: ${await file.length()} bytes');

      String cid;
      switch (_provider) {
        case 'web3storage':
          cid = await _uploadToWeb3Storage(file);
          break;
        case 'pinata':
          cid = await _uploadToPinata(file);
          break;
        case 'nftstorage':
          cid = await _uploadToNFTStorage(file);
          break;
        default:
          throw Exception('Unknown IPFS provider: $_provider');
      }

      print('Image uploaded successfully! CID: $cid');
      print('Access via: https://ipfs.io/ipfs/$cid');

      return cid;
    } catch (e) {
      print('Error uploading image: $e');
      rethrow;
    }
  }

  /// Upload metadata JSON to IPFS
  /// Returns the IPFS hash (CID)
  static Future<String> uploadMetadata(Map<String, dynamic> metadata) async {
    try {
      print('Uploading metadata to IPFS via $_provider...');
      print('Metadata: ${jsonEncode(metadata)}');

      String cid;
      switch (_provider) {
        case 'web3storage':
          cid = await _uploadJsonToWeb3Storage(metadata);
          break;
        case 'pinata':
          cid = await _uploadJsonToPinata(metadata);
          break;
        case 'nftstorage':
          cid = await _uploadJsonToNFTStorage(metadata);
          break;
        default:
          throw Exception('Unknown IPFS provider: $_provider');
      }

      print('Metadata uploaded successfully! CID: $cid');
      print('Access via: https://ipfs.io/ipfs/$cid');

      return cid;
    } catch (e) {
      print('Error uploading metadata: $e');
      rethrow;
    }
  }

  /// Create NFT metadata in standard format
  static Map<String, dynamic> createNFTMetadata({
    required String name,
    required String description,
    required String imageCID,
    Map<String, dynamic>? attributes,
  }) {
    return {
      'name': name,
      'description': description,
      'image': 'ipfs://$imageCID',
      'attributes': attributes ?? {},
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  // ==================== Web3.Storage Implementation ====================

  static Future<String> _uploadToWeb3Storage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final fileName = path.basename(file.path);

      final response = await http.post(
        Uri.parse(_web3StorageUrl),
        headers: {
          'Authorization': 'Bearer $_web3StorageToken',
          'X-NAME': fileName,
        },
        body: bytes,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['cid'] as String;
      } else {
        throw Exception(
          'Web3.Storage upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Web3.Storage error: $e');
    }
  }

  static Future<String> _uploadJsonToWeb3Storage(
    Map<String, dynamic> metadata,
  ) async {
    try {
      final jsonData = jsonEncode(metadata);
      final bytes = utf8.encode(jsonData);

      final response = await http.post(
        Uri.parse(_web3StorageUrl),
        headers: {
          'Authorization': 'Bearer $_web3StorageToken',
          'Content-Type': 'application/json',
          'X-NAME': 'metadata.json',
        },
        body: bytes,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['cid'] as String;
      } else {
        throw Exception(
          'Web3.Storage upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Web3.Storage error: $e');
    }
  }

  // ==================== Pinata Implementation ====================

  static Future<String> _uploadToPinata(File file) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_pinataUrl));

      // Add headers
      request.headers.addAll({
        'pinata_api_key': _pinataApiKey,
        'pinata_secret_api_key': _pinataSecretKey,
      });

      // Add file
      final fileName = path.basename(file.path);
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          filename: fileName,
        ),
      );

      // Add metadata
      request.fields['pinataMetadata'] = jsonEncode({'name': fileName});

      request.fields['pinataOptions'] = jsonEncode({'cidVersion': 1});

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['IpfsHash'] as String;
      } else {
        throw Exception(
          'Pinata upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Pinata error: $e');
    }
  }

  static Future<String> _uploadJsonToPinata(
    Map<String, dynamic> metadata,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.pinata.cloud/pinning/pinJSONToIPFS'),
        headers: {
          'Content-Type': 'application/json',
          'pinata_api_key': _pinataApiKey,
          'pinata_secret_api_key': _pinataSecretKey,
        },
        body: jsonEncode({
          'pinataContent': metadata,
          'pinataMetadata': {'name': 'crop-metadata.json'},
          'pinataOptions': {'cidVersion': 1},
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['IpfsHash'] as String;
      } else {
        throw Exception(
          'Pinata JSON upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Pinata JSON error: $e');
    }
  }

  // ==================== NFT.Storage Implementation ====================

  static Future<String> _uploadToNFTStorage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final fileName = path.basename(file.path);
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

      final response = await http.post(
        Uri.parse(_nftStorageUrl),
        headers: {
          'Authorization': 'Bearer $_nftStorageToken',
          'Content-Type': mimeType,
          'X-NAME': fileName,
        },
        body: bytes,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['value']['cid'] as String;
      } else {
        throw Exception(
          'NFT.Storage upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('NFT.Storage error: $e');
    }
  }

  static Future<String> _uploadJsonToNFTStorage(
    Map<String, dynamic> metadata,
  ) async {
    try {
      final jsonData = jsonEncode(metadata);
      final bytes = utf8.encode(jsonData);

      final response = await http.post(
        Uri.parse(_nftStorageUrl),
        headers: {
          'Authorization': 'Bearer $_nftStorageToken',
          'Content-Type': 'application/json',
        },
        body: bytes,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['value']['cid'] as String;
      } else {
        throw Exception(
          'NFT.Storage upload failed: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('NFT.Storage error: $e');
    }
  }

  // ==================== Utility Methods ====================

  /// Get the full IPFS URL for a given CID
  static String getIPFSUrl(String cid, {String gateway = 'ipfs.io'}) {
    return 'https://$gateway/ipfs/$cid';
  }

  /// Get the full IPFS gateway URL for a given CID
  static String getGatewayUrl(String cid) {
    // You can use different gateways:
    // - https://ipfs.io/ipfs/
    // - https://gateway.pinata.cloud/ipfs/
    // - https://cloudflare-ipfs.com/ipfs/
    // - https://dweb.link/ipfs/
    return 'https://ipfs.io/ipfs/$cid';
  }

  /// Validate if a string is a valid IPFS CID
  static bool isValidCID(String cid) {
    // Basic CID validation (CIDv0 starts with Qm, CIDv1 starts with b)
    return cid.startsWith('Qm') || cid.startsWith('b');
  }

  /// Upload both image and metadata, return both CIDs
  static Future<Map<String, String>> uploadCropData({
    required String imagePath,
    required String cropName,
    required String cropType,
    required String description,
    required double price,
    Map<String, dynamic>? additionalAttributes,
  }) async {
    try {
      // Step 1: Upload image
      print('Step 1: Uploading crop image...');
      final imageCID = await uploadImage(imagePath);

      // Step 2: Create and upload metadata
      print('Step 2: Creating metadata...');
      final metadata = {
        'name': cropName,
        'description': description,
        'image': 'ipfs://$imageCID',
        'attributes': {
          'crop_type': cropType,
          'price': price,
          'currency': 'MATIC',
          'timestamp': DateTime.now().toIso8601String(),
          ...?additionalAttributes,
        },
      };

      print('Step 3: Uploading metadata...');
      final metadataCID = await uploadMetadata(metadata);

      return {
        'imageCID': imageCID,
        'metadataCID': metadataCID,
        'imageUrl': getGatewayUrl(imageCID),
        'metadataUrl': getGatewayUrl(metadataCID),
      };
    } catch (e) {
      print('Error uploading crop data: $e');
      rethrow;
    }
  }

  /// Fetch metadata from IPFS
  static Future<Map<String, dynamic>> fetchMetadata(String cid) async {
    try {
      final url = getGatewayUrl(cid);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to fetch metadata: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching metadata: $e');
      rethrow;
    }
  }
}
