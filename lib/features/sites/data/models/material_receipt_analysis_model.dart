class MaterialReceiptAnalysisModel {
  final double totalAmount;
  final double totalQuantity;
  final int pageNumber;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<MaterialReceiptAnalysisItem> data;

  MaterialReceiptAnalysisModel({
    required this.totalAmount,
    required this.totalQuantity,
    required this.pageNumber,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.data,
  });

  factory MaterialReceiptAnalysisModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList = json['data'] ?? [];
    
    return MaterialReceiptAnalysisModel(
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      totalQuantity: (json['totalQuantity'] ?? 0.0).toDouble(),
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 20,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
      data: dataList.map((item) => MaterialReceiptAnalysisItem.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'totalQuantity': totalQuantity,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
      'totalRecords': totalRecords,
      'totalPages': totalPages,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class MaterialReceiptAnalysisItem {
  final String receiptNumber;
  final String materialName;
  final String vendorName;
  final double quantity;
  final double rate;
  final double gst;
  final double amount;
  final DateTime receiptDate;
  final String vehicleNumber;

  MaterialReceiptAnalysisItem({
    required this.receiptNumber,
    required this.materialName,
    required this.vendorName,
    required this.quantity,
    required this.rate,
    required this.gst,
    required this.amount,
    required this.receiptDate,
    required this.vehicleNumber,
  });

  factory MaterialReceiptAnalysisItem.fromJson(Map<String, dynamic> json) {
    return MaterialReceiptAnalysisItem(
      receiptNumber: json['receiptNumber']?.toString() ?? json['ReceiptNumber']?.toString() ?? '',
      materialName: json['materialName']?.toString() ?? json['Material name']?.toString() ?? '',
      vendorName: json['vendorName']?.toString() ?? json['Vendor name']?.toString() ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      rate: (json['rate'] ?? 0.0).toDouble(),
      gst: (json['gst'] ?? 0.0).toDouble(),
      amount: (json['amount'] ?? 0.0).toDouble(),
      receiptDate: json['receiptDate'] != null
          ? DateTime.parse(json['receiptDate'].toString())
          : DateTime.now(),
      vehicleNumber: json['vehicleNumber']?.toString() ?? json['vehicleNo']?.toString() ?? json['VehicleNo']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'receiptNumber': receiptNumber,
      'materialName': materialName,
      'vendorName': vendorName,
      'quantity': quantity,
      'rate': rate,
      'gst': gst,
      'amount': amount,
      'receiptDate': receiptDate.toIso8601String(),
      'vehicleNumber': vehicleNumber,
    };
  }
}
