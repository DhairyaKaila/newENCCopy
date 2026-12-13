import 'material_receipt_model.dart';

class PaginatedMaterialReceiptResponse {
  final List<MaterialReceiptModel> data;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPrevious;
  final bool hasNext;

  PaginatedMaterialReceiptResponse({
    required this.data,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPrevious,
    required this.hasNext,
  });

  factory PaginatedMaterialReceiptResponse.fromJson(Map<String, dynamic> json) {
    // New API envelope: { success, message, data: { data: [...], pagination: {...} } }
    // Also supports legacy flat shapes for safety.
    Map<String, dynamic>? payload = json;
    if (json['data'] is Map<String, dynamic>) {
      payload = json['data'] as Map<String, dynamic>;
    }

    List<dynamic> dataList = const [];
    Map<String, dynamic>? pagination;

    if (payload != null) {
      final inner = payload['data'];
      if (inner is List) {
        dataList = inner;
      } else if (inner is Map<String, dynamic>) {
        dataList = inner['data'] as List<dynamic>? ?? const [];
      } else if (payload['items'] is List) {
        dataList = payload['items'] as List<dynamic>;
      }

      final pag = payload['pagination'];
      if (pag is Map<String, dynamic>) {
        pagination = pag;
      }
    }

    final pageNumber = (pagination?['pageNumber'] ?? payload?['pageNumber'] ?? payload?['page'] ?? 1) as int;
    final totalPages = (pagination?['totalPages'] ?? payload?['totalPages'] ?? 1) as int;
    final hasNextFlag = pagination?['hasNextPage'] ?? pagination?['hasNext'] ?? payload?['hasNext'];

    return PaginatedMaterialReceiptResponse(
      data: dataList
          .map((item) => MaterialReceiptModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pageNumber: pageNumber,
      pageSize: (pagination?['pageSize'] ?? payload?['pageSize'] ?? payload?['size'] ?? 5) as int,
      totalCount: (pagination?['totalRecords'] ?? pagination?['totalCount'] ?? payload?['totalCount'] ?? payload?['total'] ?? 0) as int,
      totalPages: totalPages,
      hasPrevious: (pagination?['hasPreviousPage'] ?? pagination?['hasPrevious'] ?? payload?['hasPrevious'] ?? (pageNumber > 1)) as bool,
      hasNext: hasNextFlag != null
          ? hasNextFlag as bool
          : (pageNumber < totalPages),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((item) => item.toJson()).toList(),
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalCount': totalCount,
      'totalPages': totalPages,
      'hasPrevious': hasPrevious,
      'hasNext': hasNext,
    };
  }
}
