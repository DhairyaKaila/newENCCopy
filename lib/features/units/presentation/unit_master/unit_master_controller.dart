import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';

class Unit {
  final int unitID;
  final String unitName;
  final String unitSymbol;
  final String description;
  final bool isActive;
  final String createdDate;
  final String modifiedDate;

  Unit({
    required this.unitID,
    required this.unitName,
    required this.unitSymbol,
    required this.description,
    required this.isActive,
    required this.createdDate,
    required this.modifiedDate,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      unitID: json['unitID'] ?? 0,
      unitName: json['unitName'] ?? '',
      unitSymbol: json['unitSymbol'] ?? '',
      description: json['description'] ?? '',
      isActive: json['isActive'] ?? true,
      createdDate: json['createdDate'] ?? '',
      modifiedDate: json['modifiedDate'] ?? '',
    );
  }

  Unit copyWith({
    int? unitID,
    String? unitName,
    String? unitSymbol,
    String? description,
    bool? isActive,
    String? createdDate,
    String? modifiedDate,
  }) {
    return Unit(
      unitID: unitID ?? this.unitID,
      unitName: unitName ?? this.unitName,
      unitSymbol: unitSymbol ?? this.unitSymbol,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdDate: createdDate ?? this.createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
    );
  }
}

class UnitMasterController extends GetxController {
  var units = <Unit>[].obs;
  var filteredUnits = <Unit>[].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var searchQuery = ''.obs;
  var isDeleting = false.obs;
  var hasNextPage = false.obs;
  var isLoadingMore = false.obs;

  int _currentPage = 0;
  String _searchText = '';

  @override
  void onInit() {
    super.onInit();
    fetchUnits();
  }

  Future<void> fetchUnits() async {
    _currentPage = 0;
    isLoading.value = true;
    errorMessage.value = '';
    hasNextPage.value = false;
    isLoadingMore.value = false;

    try {
      final page = await _fetchUnitsPage(1);
      _currentPage = 1;
      units.value = page.$1;
      filteredUnits.value = page.$1;
      hasNextPage.value = page.$2;
    } catch (e) {
      errorMessage.value = _normalizeError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreUnits() async {
    if (isLoadingMore.value || !hasNextPage.value) return;

    isLoadingMore.value = true;
    try {
      final page = await _fetchUnitsPage(_currentPage + 1);
      _currentPage++;
      units.value = [...units, ...page.$1];
      filteredUnits.value = units;
      hasNextPage.value = page.$2;
    } catch (e) {
      errorMessage.value = _normalizeError(e);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> searchUnits(String query) async {
    _searchText = query.trim();
    _currentPage = 0;
    searchQuery.value = query;
    isLoading.value = true;
    isLoadingMore.value = false;
    hasNextPage.value = false;
    errorMessage.value = '';

    try {
      final page = await _fetchUnitsPage(1);
      _currentPage = 1;
      units.value = page.$1;
      filteredUnits.value = page.$1;
      hasNextPage.value = page.$2;
    } catch (e) {
      errorMessage.value = _normalizeError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<(List<Unit>, bool)> _fetchUnitsPage(int pageNumber) async {
    // Get token from SharedPreferences
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final Uri url;
    if (_searchText.isEmpty) {
      url = Uri.parse('${AppConstants.apiBaseUrl}/units?pageNumber=$pageNumber');
    } else {
      url = Uri.parse(
        '${AppConstants.apiBaseUrl}/units/search?searchText=${Uri.encodeQueryComponent(_searchText)}&pageNumber=$pageNumber',
      );
    }

    final response = await http.get(
      url,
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
      final responseData = jsonDecode(response.body);
      final innerData = responseData is Map<String, dynamic> &&
              responseData['data'] is Map<String, dynamic>
          ? responseData['data'] as Map<String, dynamic>
          : responseData;

      final records = innerData is Map<String, dynamic>
          ? (innerData['data'] ?? [])
          : innerData;
      final items = records is List<dynamic>
          ? records
              .whereType<Map<String, dynamic>>()
              .map(Unit.fromJson)
              .toList()
          : <Unit>[];

      bool hasNext = false;
      if (innerData is Map<String, dynamic>) {
        final pagination = innerData['pagination'] ?? innerData['Pagination'];
        if (pagination is Map) {
          final flag = pagination['hasNextPage'] ?? pagination['HasNextPage'];
          if (flag is bool) {
            hasNext = flag;
          } else {
            final totalPages = pagination['totalPages'] ?? pagination['TotalPages'];
            final currentPage = pagination['pageNumber'] ?? pagination['PageNumber'];
            if (totalPages is num && currentPage is num) {
              hasNext = currentPage < totalPages;
            }
          }
        }
      }

      return (items, hasNext);
    }

    final errorMsg = response.body.isNotEmpty
        ? (jsonDecode(response.body)['message'] ??
            jsonDecode(response.body)['Message'] ??
            'Failed to fetch units')
        : 'Failed to fetch units';
    throw Exception(errorMsg);
  }

  String _normalizeError(Object e) {
    final raw = e.toString();
    if (raw.contains('Connection timeout')) {
      return 'Connection timeout. Server not responding.';
    } else if (raw.contains('Connection refused')) {
      return 'Connection refused. Server may not be running.';
    } else if (raw.contains('Authentication token')) {
      return 'Authentication failed. Please login again.';
    } else if (raw.contains('Exception')) {
      return raw.replaceFirst('Exception: ', '');
    }
    return 'Failed to fetch units. Please try again.';
  }

  Future<void> deleteUnit(int unitID) async {
    isDeleting.value = true;
    try {
      // Get token from SharedPreferences
      final storageService = await StorageService.getInstance();
      final token = storageService.getString(AppConstants.authTokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please login again.');
      }

      // API call to delete unit
      final url = Uri.parse('${AppConstants.apiBaseUrl}/units/$unitID');

      final response = await http.delete(
        url,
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

      if (_isSuccessStatus(response.statusCode)) {
        _showSnackBar('Unit deleted successfully!');
        fetchUnits(); // Refresh the list
      } else {
        final errorMessage = response.body.isNotEmpty
            ? jsonDecode(response.body)['message'] ?? 'Failed to delete unit'
            : 'Failed to delete unit';
        throw Exception(errorMessage);
      }
    } catch (e) {
      String errorMsg = 'Failed to delete unit. Please try again.';
      if (e.toString().contains('Exception')) {
        errorMsg = e.toString().replaceFirst('Exception: ', '');
      }

      _showSnackBar('This unit is currently in use');
    } finally {
      isDeleting.value = false;
    }
  }

  bool _isSuccessStatus(int statusCode) => statusCode >= 200 && statusCode < 300;

  void _showSnackBar(String message) {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
