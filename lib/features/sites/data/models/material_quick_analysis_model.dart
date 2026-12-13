class MaterialQuickAnalysisModel {
  final double totalAmount;
  final List<MaterialQuickAnalysisItem> data;

  MaterialQuickAnalysisModel({
    required this.totalAmount,
    required this.data,
  });

  factory MaterialQuickAnalysisModel.fromJson(Map<String, dynamic> json) {
    return MaterialQuickAnalysisModel(
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => MaterialQuickAnalysisItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class MaterialQuickAnalysisItem {
  final String materialName;
  final double quantity;
  final double amount;
  final String unit;

  MaterialQuickAnalysisItem({
    required this.materialName,
    required this.quantity,
    required this.amount,
    required this.unit,
  });

  factory MaterialQuickAnalysisItem.fromJson(Map<String, dynamic> json) {
    return MaterialQuickAnalysisItem(
      materialName: json['materialName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'materialName': materialName,
      'quantity': quantity,
      'amount': amount,
      'unit': unit,
    };
  }
}
