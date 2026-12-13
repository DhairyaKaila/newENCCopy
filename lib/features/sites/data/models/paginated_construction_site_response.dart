import 'construction_site_model.dart';

/// PaginatedConstructionSiteResponse - Data layer model for paginated API response
/// This model represents the complete pagination response from the backend
class PaginatedConstructionSiteResponse {
  final int pageNumber;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<ConstructionSiteModel> data;

  PaginatedConstructionSiteResponse({
    required this.pageNumber,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.data,
  });

  /// Creates a PaginatedConstructionSiteResponse from JSON data
  factory PaginatedConstructionSiteResponse.fromJson(Map<String, dynamic> json) {
    // New API wraps payload: { success, message, data: { data: [...], pagination: {...} } }
    Map<String, dynamic> inner = json;
    if (json['data'] is Map<String, dynamic>) {
      final outerData = json['data'] as Map<String, dynamic>;
      if (outerData['data'] is List || outerData['pagination'] is Map) {
        inner = outerData;
      }
    }

    final dataList = inner['data'] as List<dynamic>? ?? [];

    final sites = dataList
        .map((item) => ConstructionSiteModel.fromJson(item as Map<String, dynamic>))
        .toList();

    final pagination = inner['pagination'] is Map<String, dynamic>
        ? inner['pagination'] as Map<String, dynamic>
        : null;

    return PaginatedConstructionSiteResponse(
      pageNumber: pagination?['pageNumber'] ?? inner['pageNumber'] ?? 1,
      pageSize: pagination?['pageSize'] ?? inner['pageSize'] ?? 5,
      totalRecords: pagination?['totalRecords'] ?? inner['totalRecords'] ?? 0,
      totalPages: pagination?['totalPages'] ?? inner['totalPages'] ?? 0,
      data: sites,
    );
  }

  /// Converts the response to JSON
  Map<String, dynamic> toJson() {
    return {
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalRecords': totalRecords,
      'totalPages': totalPages,
      'data': data.map((site) => site.toJson()).toList(),
    };
  }

  /// Returns true if there are more pages to load
  bool get hasNextPage => pageNumber < totalPages;

  /// Returns true if this is the first page
  bool get isFirstPage => pageNumber == 1;
}
