import 'dart:convert';

import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:http/http.dart' as http;

import '../models/vendor_model.dart';

class VendorPageResult {
  final List<VendorModel> items;
  final bool hasNextPage;

  VendorPageResult({required this.items, required this.hasNextPage});
}

abstract class VendorRemoteDataSource {
  Future<List<VendorModel>> getVendors();
  Future<VendorPageResult> getVendorsPage({required int pageNumber});
  Future<VendorPageResult> searchVendorsPage({
    required String searchText,
    required int pageNumber,
  });

  Future<VendorModel> getVendorById(int vendorID);

  Future<void> addVendor({
    required String vendorName,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String gstNumber,
    required String panNumber,
    required String contactPerson,
    required String contactNumber,
    required String email,
    required String remarks,
    required bool isActive,
  });

  Future<void> updateVendor({
    required int vendorID,
    required String vendorName,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String gstNumber,
    required String panNumber,
    required String contactPerson,
    required String contactNumber,
    required String email,
    required String remarks,
    required bool isActive,
  });

  Future<void> deleteVendor(int vendorID);

  Future<List<Map<String, dynamic>>> getVendorList({String? searchText});
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getVendorListPage({String? searchText, required int pageNumber});
}

class VendorRemoteDataSourceImpl implements VendorRemoteDataSource {
  VendorRemoteDataSourceImpl({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _requestTimeout = Duration(seconds: 30);

  @override
  Future<List<VendorModel>> getVendors() async {
    final allVendors = <VendorModel>[];
    var pageNumber = 1;

    while (true) {
      final page = await getVendorsPage(pageNumber: pageNumber);
      allVendors.addAll(page.items);
      if (!page.hasNextPage) break;
      pageNumber++;
    }

    return allVendors;
  }

  @override
  Future<VendorPageResult> getVendorsPage({required int pageNumber}) {
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/vendors?pageNumber=$pageNumber',
    );
    return _fetchVendorsPage(uri);
  }

  @override
  Future<VendorPageResult> searchVendorsPage({
    required String searchText,
    required int pageNumber,
  }) {
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/vendors/search?searchText=${Uri.encodeQueryComponent(searchText)}&pageNumber=$pageNumber',
    );
    return _fetchVendorsPage(uri);
  }

  Future<VendorPageResult> _fetchVendorsPage(Uri uri) async {
    final response = await _client
        .get(uri, headers: await _authorizedHeaders())
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      if (response.body.trim().isEmpty) {
        return VendorPageResult(items: const [], hasNextPage: false);
      }

      final decoded = jsonDecode(response.body);
      final innerData =
          decoded is Map<String, dynamic> &&
              decoded['data'] is Map<String, dynamic>
          ? decoded['data'] as Map<String, dynamic>
          : decoded;

      final records = innerData is Map<String, dynamic>
          ? (innerData['data'] ?? [])
          : innerData;
      final items = records is List<dynamic>
          ? records
                .whereType<Map<String, dynamic>>()
                .map(VendorModel.fromJson)
                .toList(growable: false)
          : const <VendorModel>[];

      bool hasNextPage = false;
      if (innerData is Map<String, dynamic>) {
        final pagination = innerData['pagination'] ?? innerData['Pagination'];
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
      }

      return VendorPageResult(items: items, hasNextPage: hasNextPage);
    }

    throw Exception(
      _extractErrorMessage(
        response,
        fallbackMessage: 'Failed to load vendors.',
      ),
    );
  }

  @override
  Future<VendorModel> getVendorById(int vendorID) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/vendors/$vendorID');
    final response = await _client
        .get(uri, headers: await _authorizedHeaders())
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      final decoded = jsonDecode(response.body);
      final data = decoded is Map<String, dynamic>
          ? (decoded['data'] ?? decoded)
          : decoded;
      return VendorModel.fromJson(data as Map<String, dynamic>);
    }

    throw Exception(
      _extractErrorMessage(response, fallbackMessage: 'Failed to load vendor.'),
    );
  }

  @override
  Future<void> addVendor({
    required String vendorName,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String gstNumber,
    required String panNumber,
    required String contactPerson,
    required String contactNumber,
    required String email,
    required String remarks,
    required bool isActive,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/vendors');
    final headers = await _authorizedHeaders();
    final body = jsonEncode(<String, dynamic>{
      'vendorName': vendorName.trim(),
      'address': address.trim(),
      'city': city.trim(),
      'state': state.trim(),
      'pincode': pincode.trim(),
      'gstNumber': gstNumber.trim(),
      'panNumber': panNumber.trim(),
      'contactPerson': contactPerson.trim(),
      'contactNumber': contactNumber.trim(),
      'email': email.trim(),
      'remarks': remarks.trim(),
      'isActive': isActive,
    });

    final response = await _client
        .post(uri, headers: headers, body: body)
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      return;
    }

    throw Exception(
      _extractErrorMessage(response, fallbackMessage: 'Failed to add vendor.'),
    );
  }

  @override
  Future<void> updateVendor({
    required int vendorID,
    required String vendorName,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String gstNumber,
    required String panNumber,
    required String contactPerson,
    required String contactNumber,
    required String email,
    required String remarks,
    required bool isActive,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/vendors/$vendorID');
    final body = jsonEncode(<String, dynamic>{
      'vendorName': vendorName.trim(),
      'address': address.trim(),
      'city': city.trim(),
      'state': state.trim(),
      'pincode': pincode.trim(),
      'gstNumber': gstNumber.trim(),
      'panNumber': panNumber.trim(),
      'contactPerson': contactPerson.trim(),
      'contactNumber': contactNumber.trim(),
      'email': email.trim(),
      'remarks': remarks.trim(),
      'isActive': isActive,
    });

    final response = await _client
        .put(uri, headers: await _authorizedHeaders(), body: body)
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      return;
    }

    throw Exception(
      _extractErrorMessage(
        response,
        fallbackMessage: 'Failed to update vendor.',
      ),
    );
  }

  @override
  Future<void> deleteVendor(int vendorID) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/vendors/$vendorID');
    final response = await _client
        .delete(uri, headers: await _authorizedHeaders())
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      return;
    }

    throw Exception(
      _extractErrorMessage(
        response,
        fallbackMessage: 'Failed to delete vendor.',
      ),
    );
  }

  @override
  Future<({List<Map<String, dynamic>> items, bool hasNextPage})>
  getVendorListPage({String? searchText, required int pageNumber}) async {
    final page = await _fetchVendorPage(pageNumber, searchText);
    return (items: page.items, hasNextPage: page.hasNextPage);
  }

  @override
  Future<List<Map<String, dynamic>>> getVendorList({String? searchText}) async {
    // Fetch page 1 first to learn totalPages, then fetch remaining pages in parallel.
    final first = await _fetchVendorPage(1, searchText);
    final allItems = <Map<String, dynamic>>[...first.items];

    if (first.hasNextPage) {
      final remaining = await Future.wait(
        List.generate(
          first.totalPages - 1,
          (i) => _fetchVendorPage(i + 2, searchText),
        ),
      );
      for (final page in remaining) {
        allItems.addAll(page.items);
      }
    }

    return allItems;
  }

  Future<({List<Map<String, dynamic>> items, bool hasNextPage, int totalPages})>
  _fetchVendorPage(int pageNumber, String? searchText) async {
    final params = <String, String>{'pageNumber': '$pageNumber'};
    if (searchText != null && searchText.trim().isNotEmpty) {
      params['searchText'] = searchText.trim();
    }
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/vendors/list',
    ).replace(queryParameters: params);

    final response = await _client
        .get(uri, headers: await _authorizedHeaders())
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (!_isSuccess(response.statusCode)) {
      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to load vendors.',
        ),
      );
    }

    final decoded = jsonDecode(response.body);
    final innerData =
        decoded is Map<String, dynamic> &&
            decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;

    final records = innerData is Map<String, dynamic>
        ? (innerData['data'] ?? [])
        : innerData;
    final items = records is List<dynamic>
        ? records
              .whereType<Map<String, dynamic>>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : <Map<String, dynamic>>[];

    var totalPages = 1;
    var hasNextPage = false;
    if (innerData is Map<String, dynamic>) {
      final pagination = innerData['pagination'] ?? innerData['Pagination'];
      if (pagination is Map) {
        final tp = pagination['totalPages'] ?? pagination['TotalPages'];
        if (tp is num) totalPages = tp.toInt();
        final flag = pagination['hasNextPage'] ?? pagination['HasNextPage'];
        if (flag is bool) {
          hasNextPage = flag;
        } else {
          final currentPage =
              pagination['pageNumber'] ?? pagination['PageNumber'];
          if (currentPage is num) {
            hasNextPage = currentPage < totalPages;
          }
        }
      }
    }

    return (items: items, hasNextPage: hasNextPage, totalPages: totalPages);
  }

  Future<Map<String, String>> _authorizedHeaders() async {
    final storageService = await StorageService.getInstance();
    final token = storageService.getString(AppConstants.authTokenKey);

    if (token == null || token.trim().isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    return <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  bool _isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

  String _extractErrorMessage(
    http.Response response, {
    required String fallbackMessage,
  }) {
    if (response.body.trim().isEmpty) {
      return fallbackMessage;
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final directMessage =
            decoded['message'] ??
            decoded['Message'] ??
            decoded['error'] ??
            decoded['title'];
        if (directMessage is String && directMessage.trim().isNotEmpty) {
          return directMessage.trim();
        }

        final errors = decoded['errors'];
        if (errors is Map<String, dynamic>) {
          for (final value in errors.values) {
            if (value is List && value.isNotEmpty) {
              final firstError = value.first;
              if (firstError is String && firstError.trim().isNotEmpty) {
                return firstError.trim();
              }
            }
          }
        }
      }

      if (decoded is String && decoded.trim().isNotEmpty) {
        return decoded.trim();
      }
    } catch (_) {
      // ignore parsing errors
    }

    return fallbackMessage;
  }
}
