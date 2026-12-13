class MaterialReceiptGroupedAnalysisModel {
  final double totalAmount;
  final double totalQuantity;
  final List<GroupedVendorData> data;

  MaterialReceiptGroupedAnalysisModel({
    required this.totalAmount,
    required this.totalQuantity,
    required this.data,
  });

  factory MaterialReceiptGroupedAnalysisModel.fromJson(Map<String, dynamic> json) {
    return MaterialReceiptGroupedAnalysisModel(
      totalAmount: (json['totalAmount'] as num).toDouble(),
      totalQuantity: (json['totalQuantity'] as num).toDouble(),
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => GroupedVendorData.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'totalQuantity': totalQuantity,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class GroupedVendorData {
  final int vendorID;
  final String vendorName;
  final double totalQuantity;
  final double totalAmount;
  final List<GroupedMaterialData> materials;

  GroupedVendorData({
    required this.vendorID,
    required this.vendorName,
    required this.totalQuantity,
    required this.totalAmount,
    required this.materials,
  });

  factory GroupedVendorData.fromJson(Map<String, dynamic> json) {
    return GroupedVendorData(
      vendorID: json['vendorID'] as int,
      vendorName: json['vendorName'] as String,
      totalQuantity: (json['totalQuantity'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      materials: (json['materials'] as List<dynamic>?)
              ?.map((item) => GroupedMaterialData.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vendorID': vendorID,
      'vendorName': vendorName,
      'totalQuantity': totalQuantity,
      'totalAmount': totalAmount,
      'materials': materials.map((item) => item.toJson()).toList(),
    };
  }
}

class GroupedMaterialData {
  final int materialID;
  final String materialName;
  final double quantity;
  final double amount;

  GroupedMaterialData({
    required this.materialID,
    required this.materialName,
    required this.quantity,
    required this.amount,
  });

  factory GroupedMaterialData.fromJson(Map<String, dynamic> json) {
    return GroupedMaterialData(
      materialID: json['materialID'] as int,
      materialName: json['materialName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'materialID': materialID,
      'materialName': materialName,
      'quantity': quantity,
      'amount': amount,
    };
  }
}
