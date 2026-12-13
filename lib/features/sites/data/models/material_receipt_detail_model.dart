class MaterialReceiptDetailModel {
  final int receiptID;
  final String receiptNumber;
  final DateTime receiptDate;
  final int siteID;
  final String? siteName;
  final int vendorID;
  final String? vendorName;
  final int materialID;
  final String? materialName;
  final int? unitID;
  final String? unitName;
  final String? unitSymbol;
  final String? receivedByPerson;
  final double quantity;
  final double rate;
  final double gst;
  final double amount;
  final String? invoiceNumber;
  final DateTime? invoiceDate;
  final String challanNumber;
  final DateTime challanDate;
  final String vehicleNumber;
  final String? remarks;
  final String? challanPhoto;
  final bool isApproved;
  final int? approvedByUserID;
  final String? approvedByUserName;
  final DateTime? approvedDate;
  final DateTime createdDate;
  final DateTime modifiedDate;

  MaterialReceiptDetailModel({
    required this.receiptID,
    required this.receiptNumber,
    required this.receiptDate,
    required this.siteID,
    this.siteName,
    required this.vendorID,
    this.vendorName,
    required this.materialID,
    this.materialName,
    this.unitID,
    this.unitName,
    this.unitSymbol,
    this.receivedByPerson,
    required this.quantity,
    required this.rate,
    required this.gst,
    required this.amount,
    this.invoiceNumber,
    this.invoiceDate,
    required this.challanNumber,
    required this.challanDate,
    required this.vehicleNumber,
    this.remarks,
    this.challanPhoto,
    required this.isApproved,
    this.approvedByUserID,
    this.approvedByUserName,
    this.approvedDate,
    required this.createdDate,
    required this.modifiedDate,
  });

  factory MaterialReceiptDetailModel.fromJson(Map<String, dynamic> json) {
    return MaterialReceiptDetailModel(
      receiptID: json['receiptID'] as int? ?? 0,
      receiptNumber: json['receiptNumber'] as String? ?? '',
      receiptDate: json['receiptDate'] != null ? DateTime.parse(json['receiptDate'].toString()) : DateTime.now(),
      siteID: json['siteID'] as int? ?? 0,
      siteName: json['siteName'] as String?,
      vendorID: json['vendorID'] as int? ?? 0,
      vendorName: json['vendorName'] as String?,
      materialID: json['materialID'] as int? ?? 0,
      materialName: json['materialName'] as String?,
      unitID: json['unitID'] as int?,
      unitName: json['unitName'] as String?,
      unitSymbol: json['unitSymbol'] as String?,
      receivedByPerson: json['receivedByPerson'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      invoiceNumber: json['invoiceNumber'] as String?,
      invoiceDate: json['invoiceDate'] != null ? DateTime.parse(json['invoiceDate'].toString()) : null,
      challanNumber: json['challanNumber'] as String? ?? '',
      challanDate: json['challanDate'] != null ? DateTime.parse(json['challanDate'].toString()) : DateTime.now(),
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      remarks: json['remarks'] as String?,
      challanPhoto: json['challanPhoto'] as String?,
      isApproved: json['isApproved'] as bool? ?? false,
      approvedByUserID: json['approvedByUserID'] as int?,
      approvedByUserName: json['approvedByUserName'] as String?,
      approvedDate: json['approvedDate'] != null ? DateTime.parse(json['approvedDate'].toString()) : null,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'].toString()) : DateTime.now(),
      modifiedDate: json['modifiedDate'] != null ? DateTime.parse(json['modifiedDate'].toString()) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'receiptID': receiptID,
      'receiptNumber': receiptNumber,
      'receiptDate': receiptDate.toIso8601String(),
      'siteID': siteID,
      'siteName': siteName,
      'vendorID': vendorID,
      'vendorName': vendorName,
      'materialID': materialID,
      'materialName': materialName,
      'unitID': unitID,
      'unitName': unitName,
      'unitSymbol': unitSymbol,
      'receivedByPerson': receivedByPerson,
      'quantity': quantity,
      'rate': rate,
      'gst': gst,
      'amount': amount,
      'invoiceNumber': invoiceNumber,
      'invoiceDate': invoiceDate?.toIso8601String(),
      'challanNumber': challanNumber,
      'challanDate': challanDate.toIso8601String(),
      'vehicleNumber': vehicleNumber,
      'remarks': remarks,
      'challanPhoto': challanPhoto,
      'isApproved': isApproved,
      'approvedByUserID': approvedByUserID,
      'approvedByUserName': approvedByUserName,
      'approvedDate': approvedDate?.toIso8601String(),
      'createdDate': createdDate.toIso8601String(),
      'modifiedDate': modifiedDate.toIso8601String(),
    };
  }
}
