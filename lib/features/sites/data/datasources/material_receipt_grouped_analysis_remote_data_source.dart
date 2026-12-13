import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../models/material_receipt_grouped_analysis_model.dart';

abstract class MaterialReceiptGroupedAnalysisRemoteDataSource {
  Future<MaterialReceiptGroupedAnalysisModel> getMaterialReceiptGroupedAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  });
}

class MaterialReceiptGroupedAnalysisRemoteDataSourceImpl implements MaterialReceiptGroupedAnalysisRemoteDataSource {
  final http.Client client;

  MaterialReceiptGroupedAnalysisRemoteDataSourceImpl({required this.client});

  @override
  Future<MaterialReceiptGroupedAnalysisModel> getMaterialReceiptGroupedAnalysis({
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

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/api/MaterialReceipt/analysis/grouped')
        .replace(queryParameters: queryParams);


    final response = await client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );


    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body) as Map<String, dynamic>;
      return MaterialReceiptGroupedAnalysisModel.fromJson(jsonData);
    } else if (response.statusCode == 400) {
      throw Exception('Bad Request: Invalid parameters');
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: Please login again');
    } else if (response.statusCode == 404) {
      throw Exception('Analysis endpoint not found');
    } else if (response.statusCode == 500) {
      throw Exception('Server Error: Please try again later');
    } else {
      throw Exception('Failed to load grouped analysis: ${response.statusCode}');
    }
  }
}
