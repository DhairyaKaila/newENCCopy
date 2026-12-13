class VendorMaterialTotalModel {
  final int? materialID;
  final String materialName;
  final int? unitID;
  final String unitName;
  final String unitSymbol;
  final int receiptCount;
  final double totalQuantity;
  final double totalAmount;

  VendorMaterialTotalModel({
    this.materialID,
    required this.materialName,
    this.unitID,
    required this.unitName,
    required this.unitSymbol,
    required this.receiptCount,
    required this.totalQuantity,
    required this.totalAmount,
  });

  factory VendorMaterialTotalModel.fromJson(Map<String, dynamic> json) {
    int? parseId(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String && v.isNotEmpty) return int.tryParse(v);
      return null;
    }

    double parseDouble(dynamic v) {
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '0') ?? 0;
    }

    int parseInt(dynamic v) {
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '0') ?? 0;
    }

    String str(dynamic v) => (v ?? '').toString();

    return VendorMaterialTotalModel(
      materialID: parseId(
        json['materialID'] ??
            json['MaterialID'] ??
            json['materialId'] ??
            json['id'],
      ),
      materialName: str(
        json['materialName'] ?? json['MaterialName'] ?? json['name'],
      ),
      unitID: parseId(
        json['unitID'] ?? json['UnitID'] ?? json['unitId'] ?? json['unitID'],
      ),
      unitName: str(json['unitName'] ?? json['UnitName']),
      unitSymbol: str(json['unitSymbol'] ?? json['UnitSymbol'] ?? json['unit']),
      receiptCount: parseInt(
        json['receiptCount'] ?? json['ReceiptCount'] ?? json['receipts'],
      ),
      totalQuantity: parseDouble(
        json['totalQuantity'] ??
            json['TotalQuantity'] ??
            json['quantity'] ??
            json['totalQty'],
      ),
      totalAmount: parseDouble(
        json['totalAmount'] ?? json['TotalAmount'] ?? json['amount'],
      ),
    );
  }
}

class VendorMaterialTotalsResponse {
  final int? vendorID;
  final String vendorName;
  final List<VendorMaterialTotalModel> data;

  VendorMaterialTotalsResponse({
    this.vendorID,
    required this.vendorName,
    required this.data,
  });

  factory VendorMaterialTotalsResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> payload = json;
    if (json['data'] is Map<String, dynamic>) {
      payload = json['data'] as Map<String, dynamic>;
    }

    List<dynamic> dataList = const [];
    final inner = payload['data'];
    if (inner is List) {
      dataList = inner;
    } else if (inner is Map<String, dynamic> && inner['data'] is List) {
      dataList = inner['data'] as List<dynamic>;
    }

    int? parseId(dynamic v) {
      if (v is num) return v.toInt();
      if (v is String && v.isNotEmpty) return int.tryParse(v);
      return null;
    }

    return VendorMaterialTotalsResponse(
      vendorID: parseId(
        payload['vendorID'] ?? payload['VendorID'] ?? payload['vendorId'],
      ),
      vendorName: (payload['vendorName'] ?? payload['VendorName'] ?? '')
          .toString(),
      data: dataList
          .map(
            (item) =>
                VendorMaterialTotalModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
