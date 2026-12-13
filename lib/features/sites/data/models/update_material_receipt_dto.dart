class UpdateMaterialReceiptDto {
  final String receiptNumber;
  final DateTime receiptDate;
  final int siteID;
  final int vendorID;
  final int materialID;
  final int? unitID;
  final double quantity;
  final double rate;
  final double gst;
  final String? invoiceNumber;
  final DateTime? invoiceDate;
  final String challanNumber;
  final DateTime challanDate;
  final String vehicleNumber;
  final String? receivedByPerson;
  final String? remarks;
  final String? challanPhoto;
  final bool isApproved;

  UpdateMaterialReceiptDto({
    required this.receiptNumber,
    required this.receiptDate,
    required this.siteID,
    required this.vendorID,
    required this.materialID,
    this.unitID,
    required this.quantity,
    required this.rate,
    required this.gst,
    this.invoiceNumber,
    this.invoiceDate,
    required this.challanNumber,
    required this.challanDate,
    required this.vehicleNumber,
    this.receivedByPerson,
    this.remarks,
    this.challanPhoto,
    this.isApproved = false,
  });

  static String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toJson() {
    return {
      'receiptNumber': receiptNumber,
      'receiptDate': _formatDate(receiptDate),
      'siteId': siteID,
      'vendorId': vendorID,
      'materialId': materialID,
      'unitId': unitID,
      'quantity': quantity,
      'rate': rate,
      'vehicleNumber': vehicleNumber,
      'receivedByPerson': receivedByPerson,
      'challanNumber': challanNumber,
      'challanDate': _formatDate(challanDate),
      'remarks': remarks,
      'gst': gst,
      'isApproved': isApproved,
      'invoiceNumber': invoiceNumber,
      'invoiceDate': invoiceDate != null ? _formatDate(invoiceDate!) : null,
      'challanPhoto': challanPhoto,
    };
  }
}
