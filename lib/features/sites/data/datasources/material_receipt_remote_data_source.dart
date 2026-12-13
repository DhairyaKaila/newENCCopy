import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../models/material_receipt_model.dart';
import '../models/paginated_material_receipt_response.dart';
import '../models/material_receipt_detail_model.dart';
import '../models/update_material_receipt_dto.dart';

abstract class MaterialReceiptRemoteDataSource {
  Future<PaginatedMaterialReceiptResponse> getMaterialReceipts({
    required int pageNumber,
    required int pageSize,
    int? siteID,
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<PaginatedMaterialReceiptResponse> searchMaterialReceipts({
    required String keyword,
    required int pageNumber,
    required int pageSize,
    int? siteId,
  });

  Future<void> createMaterialReceipt(Map<String, dynamic> receiptData);

  Future<void> deleteMaterialReceipt(int id, {int? siteId});

  Future<MaterialReceiptDetailModel> getMaterialReceiptById(
    int id, {
    int? siteId,
  });

  Future<void> updateMaterialReceipt(int id, UpdateMaterialReceiptDto dto);

  Future<List<MaterialReceiptDetailModel>> getMaterialReceiptAnalysis({
    int? vendorID,
    required int siteId,
    int? materialID,
    DateTime? startDate,
    DateTime? endDate,
  });
}

class MaterialReceiptRemoteDataSourceImpl
    implements MaterialReceiptRemoteDataSource {
  final http.Client client;

  MaterialReceiptRemoteDataSourceImpl({required this.client});

  Future<Map<String, String>> _authorizedHeaders() async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  String _errorMessage(http.Response response, String fallback) {
    if (response.body.isEmpty) return fallback;
    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        final errors = data['errors'];
        if (errors is Map<String, dynamic> && errors.isNotEmpty) {
          final messages = <String>[];
          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          if (messages.isNotEmpty) return messages.join('\n');
        }
        return (data['message'] ?? data['Message'] ?? data['title'] ?? fallback)
            .toString();
      }
    } catch (_) {}
    return fallback;
  }

  @override
  Future<PaginatedMaterialReceiptResponse> getMaterialReceipts({
    required int pageNumber,
    required int pageSize,
    int? siteID,
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final headers = await _authorizedHeaders();

    final queryParams = <String, String>{'pageNumber': pageNumber.toString()};

    if (siteID != null) {
      queryParams['siteId'] = siteID.toString();
    }

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/material-receipts',
    ).replace(queryParameters: queryParams);

    final response = await client
        .get(uri, headers: headers)
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    // Debug: print raw API response
    print('Material Receipts API -> ${uri.toString()}');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return PaginatedMaterialReceiptResponse.fromJson(jsonData);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(
        'Access denied. You do not have permission to access this resource.',
      );
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to fetch material receipts'),
      );
    }
  }

  @override
  Future<PaginatedMaterialReceiptResponse> searchMaterialReceipts({
    required String keyword,
    required int pageNumber,
    required int pageSize,
    int? siteId,
  }) async {
    final headers = await _authorizedHeaders();

    final queryParams = <String, String>{
      'searchText': keyword,
      'pageNumber': pageNumber.toString(),
    };

    if (siteId != null) {
      queryParams['siteId'] = siteId.toString();
    }

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/material-receipts/search',
    ).replace(queryParameters: queryParams);

    final response = await client
        .get(uri, headers: headers)
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    // Debug: print raw API response
    print('Material Receipts Search API -> ${uri.toString()}');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return PaginatedMaterialReceiptResponse.fromJson(jsonData);
    } else if (response.statusCode == 400) {
      throw Exception(
        _errorMessage(response, 'Bad request. Please check your input.'),
      );
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to search material receipts'),
      );
    }
  }

  @override
  Future<void> createMaterialReceipt(Map<String, dynamic> receiptData) async {
    final headers = await _authorizedHeaders();

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/material-receipts');

    final response = await client
        .post(uri, headers: headers, body: jsonEncode(receiptData))
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    print('Create Material Receipt API -> $uri');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return;
    } else if (response.statusCode == 400) {
      throw Exception(
        _errorMessage(response, 'Bad request. Please check your input.'),
      );
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(
        'Access denied. You do not have permission to create material receipts.',
      );
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to create material receipt'),
      );
    }
  }

  @override
  Future<void> deleteMaterialReceipt(int id, {int? siteId}) async {
    final headers = await _authorizedHeaders();

    final queryParams = <String, String>{};
    if (siteId != null) {
      queryParams['siteId'] = siteId.toString();
    }

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/material-receipts/$id',
    ).replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await client
        .delete(uri, headers: headers)
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    } else if (response.statusCode == 400) {
      throw Exception(
        _errorMessage(response, 'Bad request. Please check your input.'),
      );
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(
        'Access denied. You do not have permission to delete material receipts.',
      );
    } else if (response.statusCode == 404) {
      throw Exception('Material receipt not found.');
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to delete material receipt'),
      );
    }
  }

  @override
  Future<MaterialReceiptDetailModel> getMaterialReceiptById(
    int id, {
    int? siteId,
  }) async {
    final headers = await _authorizedHeaders();

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/material-receipts/$id');

    final response = await client
        .get(uri, headers: headers)
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    print('Get Material Receipt By ID API -> $uri');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final data =
          jsonData is Map<String, dynamic> &&
              jsonData['data'] is Map<String, dynamic>
          ? (jsonData['data']['data'] ?? jsonData['data'])
          : jsonData;
      return MaterialReceiptDetailModel.fromJson(data as Map<String, dynamic>);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 404) {
      throw Exception('Material receipt not found.');
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to fetch material receipt'),
      );
    }
  }

  @override
  Future<void> updateMaterialReceipt(
    int id,
    UpdateMaterialReceiptDto dto,
  ) async {
    final headers = await _authorizedHeaders();

    final uri = Uri.parse('${AppConstants.apiBaseUrl}/material-receipts/$id');

    final response = await client
        .put(uri, headers: headers, body: jsonEncode(dto.toJson()))
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    print('Update Material Receipt API -> $uri');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    } else if (response.statusCode == 400) {
      throw Exception(
        _errorMessage(response, 'Bad request. Please check your input.'),
      );
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(
        'Access denied. You do not have permission to update material receipts.',
      );
    } else if (response.statusCode == 404) {
      throw Exception('Material receipt not found.');
    } else {
      throw Exception(
        _errorMessage(response, 'Failed to update material receipt'),
      );
    }
  }

  @override
  Future<List<MaterialReceiptDetailModel>> getMaterialReceiptAnalysis({
    int? vendorID,
    required int siteId,
    int? materialID,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final headers = await _authorizedHeaders();

    final queryParams = <String, String>{'siteId': siteId.toString()};

    if (vendorID != null) {
      queryParams['vendorID'] = vendorID.toString();
    }

    if (materialID != null) {
      queryParams['materialID'] = materialID.toString();
    }

    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String();
    }

    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String();
    }

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/material-receipts/analysis',
    ).replace(queryParameters: queryParams);

    final response = await client
        .get(uri, headers: headers)
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      List<dynamic> dataList;
      if (jsonData is List) {
        dataList = jsonData;
      } else if (jsonData is Map<String, dynamic>) {
        final inner = jsonData['data'];
        if (inner is Map<String, dynamic> && inner['data'] is List) {
          dataList = inner['data'] as List<dynamic>;
        } else {
          dataList = inner as List<dynamic>? ?? [];
        }
      } else {
        throw Exception(
          'Invalid response format. Expected array or object with data field.',
        );
      }

      return dataList
          .map(
            (json) => MaterialReceiptDetailModel.fromJson(
              json as Map<String, dynamic>,
            ),
          )
          .toList();
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(
        'Access denied. You do not have permission to access this resource.',
      );
    } else if (response.statusCode == 404) {
      throw Exception('Analysis data not found.');
    } else {
      throw Exception(_errorMessage(response, 'Failed to fetch analysis data'));
    }
  }
}
