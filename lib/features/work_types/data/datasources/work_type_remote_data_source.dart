import 'dart:convert';

import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:http/http.dart' as http;

import '../models/work_type_model.dart';

abstract class WorkTypeRemoteDataSource {
  Future<List<WorkTypeModel>> getWorkTypes();

  Future<void> addWorkType({
    required String workTypeCode,
    required String workTypeName,
    required String description,
  });

  Future<void> updateWorkType({
    required int workTypeID,
    required String workTypeCode,
    required String workTypeName,
    required String description,
    required bool isActive,
  });

  Future<void> deleteWorkType(int workTypeID);
}

class WorkTypeRemoteDataSourceImpl implements WorkTypeRemoteDataSource {
  WorkTypeRemoteDataSourceImpl({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _requestTimeout = Duration(seconds: 30);

  @override
  Future<List<WorkTypeModel>> getWorkTypes() async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/api/WorkType');
    final response = await _client
        .get(uri, headers: await _authorizedHeaders())
        .timeout(
          _requestTimeout,
          onTimeout: () =>
              throw Exception('Connection timeout. Server not responding.'),
        );

    if (_isSuccess(response.statusCode)) {
      if (response.body.trim().isEmpty) {
        return const <WorkTypeModel>[];
      }

      final decoded = jsonDecode(response.body);
      final records = _extractListPayload(decoded);
      return records
          .whereType<Map<String, dynamic>>()
          .map(WorkTypeModel.fromJson)
          .toList(growable: false);
    }

    throw Exception(
      _extractErrorMessage(
        response,
        fallbackMessage: 'Failed to load work types.',
      ),
    );
  }

  @override
  Future<void> addWorkType({
    required String workTypeCode,
    required String workTypeName,
    required String description,
  }) async {
    final userID = await _getCurrentUserID();
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/api/WorkType');
    final body = jsonEncode(<String, dynamic>{
      'workTypeCode': workTypeCode,
      'workTypeName': workTypeName.trim(),
      'description': description.trim(),
      'createdByUserID': userID,
      'modifiedByUserID': userID,
      'isActive': true,
    });

    final response = await _client
        .post(uri, headers: await _authorizedHeaders(), body: body)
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
        fallbackMessage: 'Failed to add work type.',
      ),
    );
  }

  @override
  Future<void> updateWorkType({
    required int workTypeID,
    required String workTypeCode,
    required String workTypeName,
    required String description,
    required bool isActive,
  }) async {
    final userID = await _getCurrentUserID();
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/api/WorkType/$workTypeID',
    );
    final body = jsonEncode(<String, dynamic>{
      'workTypeID': workTypeID,
      'workTypeCode': workTypeCode,
      'workTypeName': workTypeName.trim(),
      'description': description.trim(),
      'isActive': isActive,
      'modifiedByUserID': userID,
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
        fallbackMessage: 'Failed to update work type.',
      ),
    );
  }

  @override
  Future<void> deleteWorkType(int workTypeID) async {
    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/api/WorkType/$workTypeID',
    );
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
        fallbackMessage: 'Failed to delete work type.',
      ),
    );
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

  Future<int> _getCurrentUserID() async {
    final storageService = await StorageService.getInstance();
    final userID = storageService.getInt(AppConstants.userIdKey);

    if (userID == null || userID <= 0) {
      throw Exception('Logged-in user not found. Please login again.');
    }

    return userID;
  }

  bool _isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

  List<dynamic> _extractListPayload(dynamic decoded) {
    if (decoded is List<dynamic>) {
      return decoded;
    }

    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['items'] ?? decoded['result'];
      if (data is List<dynamic>) {
        return data;
      }
      return const <dynamic>[];
    }

    return const <dynamic>[];
  }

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
            decoded['message'] ?? decoded['error'] ?? decoded['title'];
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
