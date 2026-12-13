import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../models/material_quick_analysis_model.dart';

abstract class MaterialQuickAnalysisRemoteDataSource {
  Future<MaterialQuickAnalysisModel> getQuickAnalysis({required int siteId});
}

class MaterialQuickAnalysisRemoteDataSourceImpl implements MaterialQuickAnalysisRemoteDataSource {
  final http.Client client;

  MaterialQuickAnalysisRemoteDataSourceImpl({required this.client});

  @override
  Future<MaterialQuickAnalysisModel> getQuickAnalysis({required int siteId}) async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/material-receipts/quick-analysis')
        .replace(queryParameters: {'siteId': siteId.toString()});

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

    // Debug: print raw API response
    print('Quick Analysis API -> ${uri.toString()}');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      // Unwrap standard envelope: { success, message, data: {...} }
      var payload = jsonData;
      if (jsonData is Map<String, dynamic> && jsonData['data'] is Map<String, dynamic>) {
        payload = jsonData['data'] as Map<String, dynamic>;
        if (payload['data'] is Map<String, dynamic> &&
            (payload['data'] as Map<String, dynamic>).containsKey('totalAmount')) {
          payload = payload['data'] as Map<String, dynamic>;
        }
      }
      return MaterialQuickAnalysisModel.fromJson(payload as Map<String, dynamic>);
    } else if (response.statusCode == 400) {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Bad request. Please check your input.')
          : 'Bad request. Please check your input.';
      throw Exception(errorMessage);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 404) {
      throw Exception('Quick analysis not found.');
    } else if (response.statusCode == 500) {
      throw Exception('Server error. Please try again later.');
    } else {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ?? jsonDecode(response.body)['message'] ?? 'Failed to fetch quick analysis')
          : 'Failed to fetch quick analysis';
      throw Exception(errorMessage);
    }
  }
}
