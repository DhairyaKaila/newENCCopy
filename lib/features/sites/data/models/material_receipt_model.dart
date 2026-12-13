class MaterialReceiptModel {
  final int? materialReceiptID;
  final String? receiptNumber;
  final int? vendorID;
  final String vendorName;
  final String materialName;
  final int? materialID;
  final int? unitID;
  final String? unitSymbol;
  final String quantity;
  final String unit;
  final String? unitName;
  final String rate;
  final String gst;
  final String amount;
  final String vehicleNo;
  final String? challanPhoto;
  final String? challanPhotoPath;
  final String? challanNumber;
  final DateTime? challanDate;
  final String? invoiceNumber;
  final DateTime? invoiceDate;
  final DateTime? receiptDate;
  final String receivedByPerson;
  final String? remarks;
  final bool isApproved;
  final int? approvedByUserID;
  final DateTime? approvedDate;
  final int? createdByUserID;
  final int? modifiedByUserID;
  final DateTime? modifiedDate;
  final int? siteID;
  final String? siteName;
  final DateTime createdAt;

  MaterialReceiptModel({
    this.materialReceiptID,
    this.receiptNumber,
    this.vendorID,
    required this.vendorName,
    required this.materialName,
    this.materialID,
    this.unitID,
    this.unitSymbol,
    required this.quantity,
    required this.unit,
    this.unitName,
    required this.rate,
    required this.gst,
    required this.amount,
    required this.vehicleNo,
    this.challanPhoto,
    this.challanPhotoPath,
    this.challanNumber,
    this.challanDate,
    this.invoiceNumber,
    this.invoiceDate,
    this.receiptDate,
    required this.receivedByPerson,
    this.remarks,
    this.isApproved = false,
    this.approvedByUserID,
    this.approvedDate,
    this.createdByUserID,
    this.modifiedByUserID,
    this.modifiedDate,
    this.siteID,
    this.siteName,
    required this.createdAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  static T? _first<T>(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      try {
        return value as T?;
      } catch (_) {
        if (T == int && value is num) return value.toInt() as T?;
        if (T == String) return value.toString() as T?;
        if (T == bool && value is num) return (value != 0) as T?;
      }
    }
    return null;
  }

  factory MaterialReceiptModel.fromJson(Map<String, dynamic> json) {
    return MaterialReceiptModel(
      materialReceiptID: _first<int>(json, ['receiptID', 'materialReceiptID', 'ReceiptID', 'id']) ??
          (_first<num>(json, ['receiptID', 'materialReceiptID'])?.toInt()),
      receiptNumber: _first<String>(json, ['receiptNumber', 'ReceiptNumber', 'receipt_no']),
      vendorID: _first<int>(json, ['vendorID', 'VendorID', 'vendorId']) ??
          (_first<num>(json, ['vendorID', 'VendorID'])?.toInt()),
      vendorName: _first<String>(json, ['vendorName', 'VendorName', 'Vendor name', 'vendor_name']) ?? '',
      materialName: _first<String>(json, ['materialName', 'MaterialName', 'Material name', 'material_name']) ?? '',
      materialID: _first<int>(json, ['materialID', 'MaterialID', 'materialId']) ??
          (_first<num>(json, ['materialID', 'MaterialID'])?.toInt()),
      unitID: _first<int>(json, ['unitID', 'UnitID', 'unitId']) ??
          (_first<num>(json, ['unitID', 'UnitID'])?.toInt()),
      unitSymbol: _first<String>(json, ['unitSymbol', 'UnitSymbol', 'unit_symbol']),
      quantity: _first(json, ['quantity', 'Quantity'])?.toString() ?? '0',
      unit: _first<String>(json, ['unit', 'Unit', 'unitName', 'UnitName']) ?? '',
      unitName: _first<String>(json, ['unitName', 'UnitName', 'unit_name']),
      rate: _first(json, ['rate', 'Rate'])?.toString() ?? '0',
      gst: _first(json, ['gst', 'GST', 'Gst'])?.toString() ?? '0',
      amount: _first(json, ['amount', 'Amount'])?.toString() ?? '0',
      vehicleNo: _first<String>(json, ['vehicleNumber', 'vehicleNo', 'VehicleNo', 'vehicle_no']) ?? '',
      challanPhoto: _first<String>(json, ['challanPhoto', 'ChallanPhoto', 'challan_photo']),
      challanPhotoPath: _first<String>(json, ['challanPhotoPath', 'ChallanPhotoPath']),
      challanNumber: _first<String>(json, ['challanNumber', 'ChallanNumber', 'challan_number']),
      challanDate: _parseDate(_first(json, ['challanDate', 'ChallanDate', 'challan_date'])),
      invoiceNumber: _first<String>(json, ['invoiceNumber', 'InvoiceNumber', 'invoice_number']),
      invoiceDate: _parseDate(_first(json, ['invoiceDate', 'InvoiceDate', 'invoice_date'])),
      receiptDate: _parseDate(_first(json, ['receiptDate', 'ReceiptDate', 'receipt_date'])),
      receivedByPerson: _first<String>(json, ['receivedByPerson', 'ReceivedByPerson', 'received_by', 'approvedByUserName']) ?? '',
      remarks: _first<String>(json, ['remarks', 'Remarks', 'remark']),
      isApproved: _first<bool>(json, ['isApproved', 'IsApproved', 'is_approved']) ?? false,
      approvedByUserID: _first<int>(json, ['approvedByUserID', 'ApprovedByUserID']) ??
          (_first<num>(json, ['approvedByUserID', 'ApprovedByUserID'])?.toInt()),
      approvedDate: _parseDate(_first(json, ['approvedDate', 'ApprovedDate', 'approved_date'])),
      createdByUserID: _first<int>(json, ['createdByUserID', 'CreatedByUserID']) ??
          (_first<num>(json, ['createdByUserID', 'CreatedByUserID'])?.toInt()),
      modifiedByUserID: _first<int>(json, ['modifiedByUserID', 'ModifiedByUserID']) ??
          (_first<num>(json, ['modifiedByUserID', 'ModifiedByUserID'])?.toInt()),
      modifiedDate: _parseDate(_first(json, ['modifiedDate', 'ModifiedDate', 'modified_date'])),
      siteID: _first<int>(json, ['siteID', 'SiteID', 'siteId', 'SiteId']) ??
          (_first<num>(json, ['siteID', 'SiteID', 'siteId'])?.toInt()),
      siteName: _first<String>(json, ['siteName', 'SiteName', 'site_name']),
      createdAt: _parseDate(_first(json, ['createdAt', 'createdDate', 'CreatedDate', 'created at'])) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'materialReceiptID': materialReceiptID,
      'receiptID': materialReceiptID,
      'receiptNumber': receiptNumber,
      'vendorID': vendorID,
      'vendorName': vendorName,
      'materialName': materialName,
      'materialID': materialID,
      'unitID': unitID,
      'unitSymbol': unitSymbol,
      'quantity': quantity,
      'unit': unit,
      'unitName': unitName,
      'rate': rate,
      'gst': gst,
      'amount': amount,
      'vehicleNo': vehicleNo,
      'challanPhoto': challanPhoto,
      'challanPhotoPath': challanPhotoPath,
      'challanNumber': challanNumber,
      'challanDate': challanDate?.toIso8601String(),
      'invoiceNumber': invoiceNumber,
      'invoiceDate': invoiceDate?.toIso8601String(),
      'receiptDate': receiptDate?.toIso8601String(),
      'receivedByPerson': receivedByPerson,
      'remarks': remarks,
      'isApproved': isApproved,
      'approvedByUserID': approvedByUserID,
      'approvedDate': approvedDate?.toIso8601String(),
      'createdByUserID': createdByUserID,
      'modifiedByUserID': modifiedByUserID,
      'modifiedDate': modifiedDate?.toIso8601String(),
      'siteID': siteID,
      'siteName': siteName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  MaterialReceiptEntity toEntity() {
    return MaterialReceiptEntity(
      materialReceiptID: materialReceiptID,
      receiptNumber: receiptNumber,
      vendorID: vendorID,
      vendorName: vendorName,
      materialName: materialName,
      materialID: materialID,
      unitID: unitID,
      unitSymbol: unitSymbol,
      quantity: quantity,
      unit: unit,
      unitName: unitName,
      rate: rate,
      gst: gst,
      amount: amount,
      vehicleNo: vehicleNo,
      challanPhoto: challanPhoto,
      challanPhotoPath: challanPhotoPath,
      challanNumber: challanNumber,
      challanDate: challanDate,
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      receiptDate: receiptDate,
      receivedByPerson: receivedByPerson,
      remarks: remarks,
      isApproved: isApproved,
      approvedByUserID: approvedByUserID,
      approvedDate: approvedDate,
      createdByUserID: createdByUserID,
      modifiedByUserID: modifiedByUserID,
      modifiedDate: modifiedDate,
      siteID: siteID,
      siteName: siteName,
      createdAt: createdAt,
    );
  }
}

class MaterialReceiptEntity {
  final int? materialReceiptID;
  final String? receiptNumber;
  final int? vendorID;
  final String vendorName;
  final String materialName;
  final int? materialID;
  final int? unitID;
  final String? unitSymbol;
  final String quantity;
  final String unit;
  final String? unitName;
  final String rate;
  final String gst;
  final String amount;
  final String vehicleNo;
  final String? challanPhoto;
  final String? challanPhotoPath;
  final String? challanNumber;
  final DateTime? challanDate;
  final String? invoiceNumber;
  final DateTime? invoiceDate;
  final DateTime? receiptDate;
  final String receivedByPerson;
  final String? remarks;
  final bool isApproved;
  final int? approvedByUserID;
  final DateTime? approvedDate;
  final int? createdByUserID;
  final int? modifiedByUserID;
  final DateTime? modifiedDate;
  final int? siteID;
  final String? siteName;
  final DateTime createdAt;

  MaterialReceiptEntity({
    this.materialReceiptID,
    this.receiptNumber,
    this.vendorID,
    required this.vendorName,
    required this.materialName,
    this.materialID,
    this.unitID,
    this.unitSymbol,
    required this.quantity,
    required this.unit,
    this.unitName,
    required this.rate,
    required this.gst,
    required this.amount,
    required this.vehicleNo,
    this.challanPhoto,
    this.challanPhotoPath,
    this.challanNumber,
    this.challanDate,
    this.invoiceNumber,
    this.invoiceDate,
    this.receiptDate,
    required this.receivedByPerson,
    this.remarks,
    this.isApproved = false,
    this.approvedByUserID,
    this.approvedDate,
    this.createdByUserID,
    this.modifiedByUserID,
    this.modifiedDate,
    this.siteID,
    this.siteName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    String? dateOnly(DateTime? d) =>
        d == null ? null : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return {
      // API field names (as returned by /material-receipts)
      'receiptID': materialReceiptID,
      'receiptNumber': receiptNumber ?? '',
      'receiptDate': dateOnly(receiptDate),
      'siteID': siteID,
      'siteName': siteName ?? '',
      'vendorID': vendorID,
      'vendorName': vendorName,
      'materialID': materialID,
      'materialName': materialName,
      'unitID': unitID,
      'unitName': unitName ?? '',
      'unitSymbol': unitSymbol ?? '',
      'quantity': quantity,
      'rate': rate,
      'gst': gst,
      'amount': amount,
      'invoiceNumber': invoiceNumber ?? '',
      'invoiceDate': dateOnly(invoiceDate),
      'challanNumber': challanNumber ?? '',
      'challanDate': dateOnly(challanDate),
      'vehicleNumber': vehicleNo,
      'receivedByPerson': receivedByPerson,
      'challanPhoto': challanPhoto,
      'remarks': remarks ?? '',
      'isApproved': isApproved,
      'approvedByUserID': approvedByUserID,
      'approvedDate': approvedDate?.toIso8601String(),
      'createdByUserID': createdByUserID,
      'modifiedByUserID': modifiedByUserID,
      'createdDate': createdAt.toIso8601String(),
      'modifiedDate': modifiedDate?.toIso8601String(),
      // Legacy keys (used by PDF/analysis/other screens)
      'materialReceiptID': materialReceiptID,
      'Vendor name': vendorName,
      'Material name': materialName,
      'Unit': unit.isNotEmpty ? unit : (unitName ?? ''),
      'Rate': rate,
      'GST': gst,
      'Amount': amount,
      'VehicleNo': vehicleNo,
      'ChallanNumber': challanNumber ?? '',
      'ChallanDate': challanDate?.toIso8601String(),
      'InvoiceNumber': invoiceNumber ?? '',
      'InvoiceDate': invoiceDate?.toIso8601String(),
      'ReceiptDate': receiptDate?.toIso8601String(),
      'ChallanPhoto': challanPhoto ?? 'Not Available',
      'ChallanPhotoPath': challanPhotoPath,
      'ReceivedByPerson': receivedByPerson,
      'Remarks': remarks ?? '',
      'siteName_legacy': siteName ?? '',
    };
  }
}
