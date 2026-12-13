class SiteVendorTotalModel {
  final int? vendorID;
  final String vendorName;
  final int receiptCount;
  final double totalAmount;

  SiteVendorTotalModel({
    this.vendorID,
    required this.vendorName,
    required this.receiptCount,
    required this.totalAmount,
  });

  factory SiteVendorTotalModel.fromJson(Map<String, dynamic> json) {
    int? parseId(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String && v.isNotEmpty) return int.tryParse(v);
      return null;
    }

    return SiteVendorTotalModel(
      vendorID: parseId(
        json['vendorID'] ?? json['VendorID'] ?? json['vendorId'] ?? json['id'],
      ),
      vendorName: (json['vendorName'] ?? json['VendorName'] ?? '')
          .toString(),
      receiptCount:
          (json['receiptCount'] ?? json['ReceiptCount'] ?? 0) is num
              ? ((json['receiptCount'] ?? json['ReceiptCount']) as num).toInt()
              : int.tryParse(
                      (json['receiptCount'] ?? json['ReceiptCount'] ?? '0')
                          .toString(),
                    ) ??
                    0,
      totalAmount:
          (json['totalAmount'] ?? json['TotalAmount'] ?? 0) is num
              ? ((json['totalAmount'] ?? json['TotalAmount']) as num)
                  .toDouble()
              : double.tryParse(
                      (json['totalAmount'] ?? json['TotalAmount'] ?? '0')
                          .toString(),
                    ) ??
                    0,
    );
  }
}

class PaginatedSiteVendorTotalResponse {
  final List<SiteVendorTotalModel> data;
  final double vendorTotalAmount;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPrevious;
  final bool hasNext;

  PaginatedSiteVendorTotalResponse({
    required this.data,
    required this.vendorTotalAmount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasPrevious,
    required this.hasNext,
  });

  factory PaginatedSiteVendorTotalResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    Map<String, dynamic> payload = json;
    if (json['data'] is Map<String, dynamic>) {
      payload = json['data'] as Map<String, dynamic>;
    }

    List<dynamic> dataList = const [];
    Map<String, dynamic>? pagination;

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

    final pageNumber =
        (pagination?['pageNumber'] ?? payload['pageNumber'] ?? 1) as int;
    final totalPages =
        (pagination?['totalPages'] ?? payload['totalPages'] ?? 1) as int;
    final hasNextFlag =
        pagination?['hasNextPage'] ?? pagination?['hasNext'] ?? payload['hasNext'];

    final rawTotal = payload['vendorTotalAmount'] ?? payload['VendorTotalAmount'];
    final vendorTotalAmount = rawTotal is num
        ? rawTotal.toDouble()
        : double.tryParse(rawTotal?.toString() ?? '0') ?? 0;

    return PaginatedSiteVendorTotalResponse(
      data: dataList
          .map(
            (item) =>
                SiteVendorTotalModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      vendorTotalAmount: vendorTotalAmount,
      pageNumber: pageNumber,
      pageSize: (pagination?['pageSize'] ?? payload['pageSize'] ?? 15) as int,
      totalCount: (pagination?['totalRecords'] ??
              pagination?['totalCount'] ??
              payload['totalCount'] ??
              payload['total'] ??
              0)
          as int,
      totalPages: totalPages,
      hasPrevious: (pagination?['hasPreviousPage'] ??
              pagination?['hasPrevious'] ??
              payload['hasPrevious'] ??
              (pageNumber > 1)) as bool,
      hasNext: hasNextFlag != null
          ? hasNextFlag as bool
          : (pageNumber < totalPages),
    );
  }
}
