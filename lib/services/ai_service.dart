import 'dart:math';
import '../services/api_service.dart';

class AIService {
  // Enhanced AI service with mock predictions for development
  static Future<double> predictYield({
    required String cropType,
    required double area,
    required String location,
    required String season,
  }) async {
    // Try real API first, fallback to mock if fails
    try {
      final result = await ApiService.predictAI(cropType, location);
      return result['yield'] ?? 75.0;
    } catch (e) {
      // Fallback to mock prediction
      return _mockPredictYield(cropType, area, location, season);
    }
  }

  // Mock AI service for yield prediction
  static Future<double> _mockPredictYield(
    String cropType,
    double area,
    String location,
    String season,
  ) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock prediction logic based on crop type and conditions
    final baseYield = _getBaseYieldForCrop(cropType);
    final locationMultiplier = _getLocationMultiplier(location);
    final seasonMultiplier = _getSeasonMultiplier(season);
    final areaEfficiency = min(
      area / 5.0,
      1.0,
    ); // Efficiency decreases with larger areas

    final predictedYield =
        baseYield * locationMultiplier * seasonMultiplier * areaEfficiency;

    // Add some randomness to simulate real-world variability
    final random = Random();
    final variation = (random.nextDouble() - 0.5) * 0.2; // ±10% variation

    return (predictedYield * (1 + variation)).clamp(0.0, 150.0);
  }

  // Mock AI service for ROI prediction
  static Future<double> predictROI({
    required String cropType,
    required double area,
    required double predictedYield,
    required double currentMarketPrice,
  }) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock ROI calculation
    final costPerHectare = _getCostPerHectare(cropType);
    final totalCost = costPerHectare * area;
    final expectedRevenue =
        predictedYield * currentMarketPrice * area / 100; // yield is percentage

    if (totalCost == 0) return 0.0;

    final roi = ((expectedRevenue - totalCost) / totalCost) * 100;

    // Add some randomness
    final random = Random();
    final variation = (random.nextDouble() - 0.5) * 0.3; // ±15% variation

    return (roi * (1 + variation)).clamp(-50.0, 300.0);
  }

  // Mock AI service for risk assessment
  static Future<Map<String, dynamic>> assessRisk({
    required String cropType,
    required String location,
    required String season,
  }) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    final random = Random();

    // Mock risk factors
    final weatherRisk = random.nextDouble() * 100;
    final marketRisk = random.nextDouble() * 100;
    final pestRisk = random.nextDouble() * 100;

    final overallRisk = (weatherRisk + marketRisk + pestRisk) / 3;

    return {
      'overallRisk': overallRisk,
      'weatherRisk': weatherRisk,
      'marketRisk': marketRisk,
      'pestRisk': pestRisk,
      'recommendations': _getRiskRecommendations(overallRisk),
    };
  }

  // Helper methods for mock calculations
  static double _getBaseYieldForCrop(String cropType) {
    switch (cropType.toLowerCase()) {
      case 'maize':
      case 'corn':
        return 85.0;
      case 'rice':
        return 75.0;
      case 'wheat':
        return 65.0;
      case 'soybean':
        return 55.0;
      case 'cotton':
        return 45.0;
      default:
        return 60.0;
    }
  }

  static double _getLocationMultiplier(String location) {
    // Mock location-based multipliers
    final locationFactors = {
      'punjab': 1.2,
      'haryana': 1.1,
      'uttar pradesh': 1.0,
      'rajasthan': 0.9,
      'madhya pradesh': 0.95,
      'maharashtra': 1.05,
      'karnataka': 1.15,
      'tamil nadu': 1.1,
      'andhra pradesh': 1.0,
      'telangana': 1.05,
    };

    return locationFactors[location.toLowerCase()] ?? 1.0;
  }

  static double _getSeasonMultiplier(String season) {
    switch (season.toLowerCase()) {
      case 'kharif':
        return 1.1;
      case 'rabi':
        return 1.0;
      case 'zaid':
        return 0.9;
      default:
        return 1.0;
    }
  }

  static double _getCostPerHectare(String cropType) {
    switch (cropType.toLowerCase()) {
      case 'maize':
      case 'corn':
        return 45000.0;
      case 'rice':
        return 52000.0;
      case 'wheat':
        return 38000.0;
      case 'soybean':
        return 35000.0;
      case 'cotton':
        return 48000.0;
      default:
        return 40000.0;
    }
  }

  static List<String> _getRiskRecommendations(double riskLevel) {
    if (riskLevel < 30) {
      return [
        'Low risk investment opportunity',
        'Consider standard crop insurance',
        'Monitor weather conditions regularly',
      ];
    } else if (riskLevel < 60) {
      return [
        'Moderate risk - consider hedging strategies',
        'Invest in comprehensive crop insurance',
        'Diversify across multiple crops if possible',
        'Regular pest monitoring recommended',
      ];
    } else {
      return [
        'High risk investment - proceed with caution',
        'Consider multiple insurance policies',
        'Implement integrated pest management',
        'Monitor market prices closely',
        'Consider smaller initial investment',
      ];
    }
  }
}
