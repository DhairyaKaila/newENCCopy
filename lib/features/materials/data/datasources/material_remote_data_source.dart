import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../models/material_model.dart';
import '../../../units/presentation/unit_master/unit_master_controller.dart';
import '../../../work_types/data/models/work_type_model.dart';

class MaterialPageResult {
  final List<MaterialModel> items;
  final bool hasNextPage;

  MaterialPageResult({required this.items, required this.hasNextPage});
}

abstract class MaterialRemoteDataSource {
  Future<MaterialModel> addMaterial({
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int createdByUserID,
    required int modifiedByUserID,
  });

  Future<List<MaterialModel>> getMaterials();
  Future<MaterialPageResult> getMaterialsPage({required int pageNumber});
  Future<MaterialPageResult> searchMaterialsPage({
    required String searchText,
    required int pageNumber,
  });
  Future<MaterialModel> updateMaterial({
    required int materialID,
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int modifiedByUserID,
  });
  Future<void> deleteMaterial(int materialID);

  Future<List<Unit>> getUnits();
  Future<List<WorkTypeModel>> getWorkTypes();

  Future<List<Map<String, dynamic>>> getMaterialList({String? searchText});
  Future<List<Map<String, dynamic>>> getUnitList({String? searchText});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getMaterialListPage({String? searchText, required int pageNumber});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getUnitListPage({String? searchText, required int pageNumber});
}

class MaterialRemoteDataSourceImpl implements MaterialRemoteDataSource {
  final http.Client client;

  MaterialRemoteDataSourceImpl({required this.client});

  @override
  Future<MaterialModel> addMaterial({
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int createdByUserID,
    required int modifiedByUserID,
  }) async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final url = Uri.parse('${AppConstants.apiBaseUrl}/materials');
    final requestBody = jsonEncode({
      'materialName': materialName,
      'remark': description,
      'category': category,
      'isActive': isActive,
    });

    final response = await client
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: requestBody,
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final responseData = jsonDecode(response.body);
      final materialJson = responseData['data'] is Map<String, dynamic>
          ? (responseData['data']['data'] ?? responseData['data'])
          : responseData;
      return MaterialModel.fromJson(materialJson);
    } else {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ??
                jsonDecode(response.body)['message'] ??
                'Failed to add material')
          : 'Failed to add material';
      throw Exception(errorMessage);
    }
  }

  @override
  Future<List<Unit>> getUnits() async {
    final allUnits = <Unit>[];
    var pageNumber = 1;

    while (true) {
      final storageService = await StorageService.getInstance();
      final token = storageService.getString(AppConstants.authTokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final url = Uri.parse(
        '${AppConstants.apiBaseUrl}/units?pageNumber=$pageNumber',
      );

      final response = await client
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Connection timeout. Server not responding.');
            },
          );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final innerData =
            responseData is Map<String, dynamic> &&
                responseData['data'] is Map<String, dynamic>
            ? responseData['data'] as Map<String, dynamic>
            : responseData;
        final records = innerData is Map<String, dynamic>
            ? (innerData['data'] ?? [])
            : innerData;
        if (records is List<dynamic>) {
          allUnits.addAll(
            records.whereType<Map<String, dynamic>>().map(
              (json) => Unit.fromJson(json),
            ),
          );
        }

        bool hasNext = false;
        if (innerData is Map<String, dynamic>) {
          final pagination = innerData['pagination'] ?? innerData['Pagination'];
          if (pagination is Map) {
            final flag = pagination['hasNextPage'] ?? pagination['HasNextPage'];
            if (flag is bool) {
              hasNext = flag;
            } else {
              final totalPages =
                  pagination['totalPages'] ?? pagination['TotalPages'];
              final currentPage =
                  pagination['pageNumber'] ?? pagination['PageNumber'];
              if (totalPages is num && currentPage is num) {
                hasNext = currentPage < totalPages;
              }
            }
          }
        }
        if (!hasNext) break;
        pageNumber++;
      } else {
        throw Exception('Failed to fetch units');
      }
    }

    return allUnits;
  }

  @override
  Future<List<MaterialModel>> getMaterials() async {
    final allMaterials = <MaterialModel>[];
    var pageNumber = 1;

    while (true) {
      final page = await getMaterialsPage(pageNumber: pageNumber);
      allMaterials.addAll(page.items);
      if (!page.hasNextPage) break;
      pageNumber++;
    }

    return allMaterials;
  }

  @override
  Future<MaterialPageResult> getMaterialsPage({required int pageNumber}) {
    final url = Uri.parse(
      '${AppConstants.apiBaseUrl}/materials?pageNumber=$pageNumber',
    );
    return _fetchMaterialsPage(url);
  }

  @override
  Future<MaterialPageResult> searchMaterialsPage({
    required String searchText,
    required int pageNumber,
  }) {
    final url = Uri.parse(
      '${AppConstants.apiBaseUrl}/materials/search?searchText=${Uri.encodeQueryComponent(searchText)}&pageNumber=$pageNumber',
    );
    return _fetchMaterialsPage(url);
  }

  Future<MaterialPageResult> _fetchMaterialsPage(Uri url) async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await client
        .get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final innerData = responseData['data'] is Map<String, dynamic>
          ? responseData['data']
          : responseData;
      final List<dynamic> jsonData =
          innerData['data'] ?? responseData['data'] ?? [];
      final pagination =
          innerData['pagination'] ??
          innerData['Pagination'] ??
          responseData['pagination'];

      bool hasNextPage = false;
      if (pagination is Map) {
        final flag = pagination['hasNextPage'] ?? pagination['HasNextPage'];
        if (flag is bool) {
          hasNextPage = flag;
        } else {
          final totalPages =
              pagination['totalPages'] ?? pagination['TotalPages'];
          final currentPage =
              pagination['pageNumber'] ?? pagination['PageNumber'];
          if (totalPages is num && currentPage is num) {
            hasNextPage = currentPage < totalPages;
          }
        }
      }

      return MaterialPageResult(
        items: jsonData.map((json) => MaterialModel.fromJson(json)).toList(),
        hasNextPage: hasNextPage,
      );
    } else {
      throw Exception('Failed to fetch materials');
    }
  }

  @override
  Future<MaterialModel> updateMaterial({
    required int materialID,
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required bool isActive,
    required int modifiedByUserID,
  }) async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final url = Uri.parse('${AppConstants.apiBaseUrl}/materials/$materialID');
    final requestBody = jsonEncode({
      'materialName': materialName,
      'remark': description,
      'category': category,
      'isActive': isActive,
    });

    final response = await client
        .put(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: requestBody,
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final responseData = jsonDecode(response.body);
      final materialJson = responseData['data'] is Map<String, dynamic>
          ? (responseData['data']['data'] ?? responseData['data'])
          : responseData;
      return MaterialModel.fromJson(materialJson);
    } else {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ??
                jsonDecode(response.body)['message'] ??
                'Failed to update material')
          : 'Failed to update material';
      throw Exception(errorMessage);
    }
  }

  @override
  Future<void> deleteMaterial(int materialID) async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final url = Uri.parse('${AppConstants.apiBaseUrl}/materials/$materialID');

    final response = await client
        .delete(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode >= 200 && response.statusCode < 300) {
    } else {
      final errorMessage = response.body.isNotEmpty
          ? (jsonDecode(response.body)['Message'] ??
                jsonDecode(response.body)['message'] ??
                'Failed to delete material')
          : 'Failed to delete material';
      throw Exception(errorMessage);
    }
  }

  @override
  Future<List<WorkTypeModel>> getWorkTypes() async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final url = Uri.parse('${AppConstants.apiBaseUrl}/api/WorkType');

    final response = await client
        .get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = jsonDecode(response.body);
      return jsonData.map((json) => WorkTypeModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch work types');
    }
  }

  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  _fetchLookupPage(
    String endpoint, {
    String? searchText,
    required int pageNumber,
  }) async {
    final params = <String, String>{'pageNumber': '$pageNumber'};
    if (searchText != null && searchText.trim().isNotEmpty) {
      params['searchText'] = searchText.trim();
    }
    final url = Uri.parse(
      '${AppConstants.apiBaseUrl}/$endpoint',
    ).replace(queryParameters: params);

    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await client
        .get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Connection timeout. Server not responding.');
          },
        );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch list');
    }

    final responseData = jsonDecode(response.body);
    final innerData =
        responseData is Map<String, dynamic> &&
            responseData['data'] is Map<String, dynamic>
        ? responseData['data'] as Map<String, dynamic>
        : responseData;
    final records = innerData is Map<String, dynamic>
        ? (innerData['data'] ?? [])
        : innerData;
    final items = records is List<dynamic>
        ? records
              .whereType<Map<String, dynamic>>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : <Map<String, dynamic>>[];

    var hasNextPage = false;
    if (innerData is Map<String, dynamic>) {
      final pagination = innerData['pagination'] ?? innerData['Pagination'];
      if (pagination is Map) {
        final flag = pagination['hasNextPage'] ?? pagination['HasNextPage'];
        if (flag is bool) {
          hasNextPage = flag;
        } else {
          final tp = pagination['totalPages'] ?? pagination['TotalPages'];
          final currentPage =
              pagination['pageNumber'] ?? pagination['PageNumber'];
          if (tp is num && currentPage is num) {
            hasNextPage = currentPage < tp;
          }
        }
      }
    }

    return (items: items, hasNextPage: hasNextPage);
  }

  Future<List<Map<String, dynamic>>> _fetchLookupList(
    String endpoint, {
    String? searchText,
  }) async {
    // Fetch page 1 first, then keep fetching until there are no more pages.
    final allItems = <Map<String, dynamic>>[];
    var pageNumber = 1;

    while (true) {
      final page = await _fetchLookupPage(
        endpoint,
        searchText: searchText,
        pageNumber: pageNumber,
      );
      allItems.addAll(page.items);
      if (!page.hasNextPage) break;
      pageNumber++;
    }

    return allItems;
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getMaterialListPage({String? searchText, required int pageNumber}) {
    return _fetchLookupPage(
      'materials/list',
      searchText: searchText,
      pageNumber: pageNumber,
    );
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getUnitListPage({String? searchText, required int pageNumber}) {
    return _fetchLookupPage(
      'units/list',
      searchText: searchText,
      pageNumber: pageNumber,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getMaterialList({String? searchText}) {
    return _fetchLookupList('materials/list', searchText: searchText);
  }

  @override
  Future<List<Map<String, dynamic>>> getUnitList({String? searchText}) {
    return _fetchLookupList('units/list', searchText: searchText);
  }
}
