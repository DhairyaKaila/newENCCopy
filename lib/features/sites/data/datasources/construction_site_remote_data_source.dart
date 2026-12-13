import 'dart:convert';

import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/construction_site_model.dart';
import '../models/paginated_construction_site_response.dart';

/// Abstract interface for construction site remote data source
/// This defines the contract for API calls related to construction sites
abstract class ConstructionSiteRemoteDataSource {
  /// Fetches paginated construction sites from the API
  /// 
  /// Parameters:
  /// - [pageNumber]: The page number to fetch (1-based)
  /// - [pageSize]: The number of items per page
  /// 
  /// Returns a [PaginatedConstructionSiteResponse] containing the sites and pagination metadata
  Future<PaginatedConstructionSiteResponse> getSites({
    required int pageNumber,
    required int pageSize,
  });

  /// Searches construction sites by keyword
  /// 
  /// Parameters:
  /// - [keyword]: The search keyword
  /// - [pageNumber]: The page number to fetch (1-based)
  /// - [pageSize]: The number of items per page
  /// 
  /// Returns a [PaginatedConstructionSiteResponse] containing the sites and pagination metadata
  Future<PaginatedConstructionSiteResponse> searchSites({
    required String keyword,
    required int pageNumber,
    required int pageSize,
  });

  /// Creates a new construction site
  /// 
  /// Parameters:
  /// - [site]: The construction site data to create
  /// - [createdByUserID]: The ID of the user creating the site
  /// 
  /// Returns the created [ConstructionSiteModel]
  Future<ConstructionSiteModel> createSite({
    required ConstructionSiteModel site,
    required int createdByUserID,
  });

  /// Updates an existing construction site
  /// 
  /// Parameters:
  /// - [id]: The ID of the site to update
  /// - [site]: The updated construction site data
  /// - [modifiedByUserID]: The ID of the user modifying the site
  /// 
  /// Returns the updated [ConstructionSiteModel]
  Future<ConstructionSiteModel> updateSite({
    required int id,
    required ConstructionSiteModel site,
    required int modifiedByUserID,
  });

  /// Deletes a construction site
  /// 
  /// Parameters:
  /// - [id]: The ID of the site to delete
  /// 
  /// Returns true if deletion was successful
  Future<bool> deleteSite({
    required int id,
  });

  /// Fetches simple construction sites (siteID and siteName only)
  /// 
  /// Returns a list of simple site data with siteID and siteName
  Future<List<Map<String, dynamic>>> getSimpleSites();
}

/// Implementation of ConstructionSiteRemoteDataSource
/// Handles actual HTTP requests to the backend API
class ConstructionSiteRemoteDataSourceImpl implements ConstructionSiteRemoteDataSource {
  ConstructionSiteRemoteDataSourceImpl({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  
  /// Request timeout duration - 30 seconds
  static const Duration _requestTimeout = Duration(seconds: 30);

  @override
  Future<PaginatedConstructionSiteResponse> getSites({
    required int pageNumber,
    required int pageSize,
  }) async {
    // Build the URI with query parameters for pagination
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/construction-sites')
        .replace(queryParameters: {
      'pageNumber': pageNumber.toString(),
    });

    try {
      // Make the GET request with authorization headers
      final response = await _client
          .get(uri, headers: await _authorizedHeaders())
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw Exception('Connection timeout. Server not responding.'),
          );

      // Check if the request was successful
      if (_isSuccess(response.statusCode)) {
        // Handle empty response
        if (response.body.trim().isEmpty) {
          return PaginatedConstructionSiteResponse(
            pageNumber: pageNumber,
            pageSize: pageSize,
            totalRecords: 0,
            totalPages: 0,
            data: [],
          );
        }

        // Parse the JSON response
        final decoded = jsonDecode(response.body);
        final paginatedResponse = PaginatedConstructionSiteResponse.fromJson(decoded);
        
        return paginatedResponse;
      }

      // Handle error responses
      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to load construction sites.',
        ),
      );
    } on http.ClientException catch (e) {
      throw Exception('No internet connection. Please check your network and try again.');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PaginatedConstructionSiteResponse> searchSites({
    required String keyword,
    required int pageNumber,
    required int pageSize,
  }) async {
    // Build the URI with query parameters for search
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/construction-sites/search')
        .replace(queryParameters: {
      'searchText': keyword,
      'pageNumber': pageNumber.toString(),
    });

    try {
      // Make the GET request with authorization headers
      final response = await _client
          .get(uri, headers: await _authorizedHeaders())
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw Exception('Connection timeout. Server not responding.'),
          );

      // Check if the request was successful
      if (_isSuccess(response.statusCode)) {
        // Handle empty response
        if (response.body.trim().isEmpty) {
          return PaginatedConstructionSiteResponse(
            pageNumber: pageNumber,
            pageSize: pageSize,
            totalRecords: 0,
            totalPages: 0,
            data: [],
          );
        }

        // Parse the JSON response
        final decoded = jsonDecode(response.body);
        final paginatedResponse = PaginatedConstructionSiteResponse.fromJson(decoded);
        
        return paginatedResponse;
      }

      // Handle error responses
      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to search construction sites.',
        ),
      );
    } on http.ClientException catch (e) {
      throw Exception('No internet connection. Please check your network and try again.');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ConstructionSiteModel> createSite({
    required ConstructionSiteModel site,
    required int createdByUserID,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/construction-sites');

    try {
      final requestBody = {
        'siteName': site.siteName,
        'address': site.address,
        'city': site.city,
        'state': site.state,
        'pincode': site.pincode,
        'contactPerson': site.contactPerson,
        'contactNumber': site.contactNumber,
        'remarks': site.remarks,
        'isActive': site.isActive,
      };

      final response = await _client
          .post(
            uri,
            headers: await _authorizedHeaders(),
            body: jsonEncode(requestBody),
          )
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw Exception('Connection timeout. Server not responding.'),
          );

      if (_isSuccess(response.statusCode)) {
        final decoded = jsonDecode(response.body);
        final siteData = decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>
            ? (decoded['data']['data'] ?? decoded['data'])
            : decoded;
        final createdSite = ConstructionSiteModel.fromJson(siteData as Map<String, dynamic>);
        return createdSite;
      }

      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to create construction site.',
        ),
      );
    } on http.ClientException catch (e) {
      throw Exception('No internet connection. Please check your network and try again.');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ConstructionSiteModel> updateSite({
    required int id,
    required ConstructionSiteModel site,
    required int modifiedByUserID,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/construction-sites/$id');

    try {
      final requestBody = {
        'siteName': site.siteName,
        'address': site.address,
        'city': site.city,
        'state': site.state,
        'pincode': site.pincode,
        'contactPerson': site.contactPerson,
        'contactNumber': site.contactNumber,
        'remarks': site.remarks,
        'isActive': site.isActive,
      };

      final response = await _client
          .put(
            uri,
            headers: await _authorizedHeaders(),
            body: jsonEncode(requestBody),
          )
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw Exception('Connection timeout. Server not responding.'),
          );

      if (_isSuccess(response.statusCode)) {
        final decoded = jsonDecode(response.body);
        final siteData = decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>
            ? (decoded['data']['data'] ?? decoded['data'])
            : decoded;
        final updatedSite = ConstructionSiteModel.fromJson(siteData as Map<String, dynamic>);
        return updatedSite;
      }

      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to update construction site.',
        ),
      );
    } on http.ClientException catch (e) {
      throw Exception('No internet connection. Please check your network and try again.');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> deleteSite({
    required int id,
  }) async {
    final uri = Uri.parse('${AppConstants.apiBaseUrl}/construction-sites/$id');

    try {
      final response = await _client
          .delete(
            uri,
            headers: await _authorizedHeaders(),
          )
          .timeout(
            _requestTimeout,
            onTimeout: () =>
                throw Exception('Connection timeout. Server not responding.'),
          );

      if (_isSuccess(response.statusCode)) {
        return true;
      }

      throw Exception(
        _extractErrorMessage(
          response,
          fallbackMessage: 'Failed to delete construction site.',
        ),
      );
    } on http.ClientException catch (e) {
      throw Exception('No internet connection. Please check your network and try again.');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getSimpleSites() async {
    final sites = <Map<String, dynamic>>[];
    var pageNumber = 1;

    while (true) {
      final response = await getSites(pageNumber: pageNumber, pageSize: 5);
      for (final site in response.data) {
        sites.add(<String, dynamic>{
          'siteID': site.siteID,
          'siteName': site.siteName,
        });
      }
      if (!response.hasNextPage) break;
      pageNumber++;
    }

    return sites;
  }

  /// Builds authorized headers with Bearer token
  /// 
  /// Retrieves the auth token from storage and adds it to the request headers
  /// Throws an exception if the token is not found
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

  /// Checks if the status code indicates success
  /// 
  /// Returns true for status codes in the 200-299 range
  bool _isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

  /// Extracts error message from the response body
  /// 
  /// Attempts to parse the error message from various possible response formats
  /// Returns a fallback message if no error message can be extracted
  String _extractErrorMessage(
    http.Response response, {
    required String fallbackMessage,
  }) {
    // Handle empty response body
    if (response.body.trim().isEmpty) {
      // Return specific message based on status code
      if (response.statusCode == 401) {
        return 'Unauthorized. Please login again.';
      }
      if (response.statusCode == 403) {
        return 'Access forbidden. You don\'t have permission to access this resource.';
      }
      if (response.statusCode == 500) {
        return 'Server error. Please try again later.';
      }
      return fallbackMessage;
    }

    try {
      final decoded = jsonDecode(response.body);
      
      // Handle different error response formats
      if (decoded is Map<String, dynamic>) {
        // Try to get direct message field
        final directMessage =
            decoded['message'] ?? decoded['error'] ?? decoded['title'];
        if (directMessage is String && directMessage.trim().isNotEmpty) {
          return directMessage.trim();
        }

        // Try to get errors from validation errors format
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

      // Handle string response
      if (decoded is String && decoded.trim().isNotEmpty) {
        return decoded.trim();
      }
    } catch (_) {
      // If parsing fails, return status code specific message
      if (response.statusCode == 401) {
        return 'Unauthorized. Please login again.';
      }
      if (response.statusCode == 403) {
        return 'Access forbidden. You don\'t have permission to access this resource.';
      }
      if (response.statusCode == 500) {
        return 'Server error. Please try again later.';
      }
    }

    return fallbackMessage;
  }
}
