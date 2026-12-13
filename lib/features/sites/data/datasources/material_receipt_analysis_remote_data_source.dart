import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../models/material_receipt_analysis_model.dart';

abstract class MaterialReceiptAnalysisRemoteDataSource {
  Future<MaterialReceiptAnalysisModel> getMaterialReceiptAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  });
}

class MaterialReceiptAnalysisRemoteDataSourceImpl implements MaterialReceiptAnalysisRemoteDataSource {
  final http.Client client;

  MaterialReceiptAnalysisRemoteDataSourceImpl({required this.client});

  @override
  Future<MaterialReceiptAnalysisModel> getMaterialReceiptAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  }) async {

    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    // Build query parameters
    final queryParams = <String, String>{};

    if (siteId != null) {
      queryParams['siteId'] = siteId.toString();
    }

    if (vendorID != null) {
      queryParams['vendorID'] = vendorID.toString();
    }

    if (materialID != null) {
      queryParams['materialID'] = materialID.toString();
    }

    if (startDate != null && startDate.isNotEmpty) {
      queryParams['startDate'] = startDate;
    }

    if (endDate != null && endDate.isNotEmpty) {
      queryParams['endDate'] = endDate;
    }

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/api/MaterialReceipt/analysis')
        .replace(queryParameters: queryParams);


    final response = await client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Connection timeout. Server not responding.');
      },
    );


    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return MaterialReceiptAnalysisModel.fromJson(jsonData);
    } else if (response.statusCode == 400) {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Bad request. Please check your input.')
          : 'Bad request. Please check your input.';
      throw Exception(errorMessage);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 404) {
      throw Exception('Material receipt analysis not found.');
    } else if (response.statusCode == 500) {
      throw Exception('Server error. Please try again later.');
    } else {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Failed to fetch material receipt analysis')
          : 'Failed to fetch material receipt analysis';
      throw Exception(errorMessage);
    }
  }
}
