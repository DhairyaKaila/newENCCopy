import '../../data/models/material_receipt_analysis_model.dart';

abstract class MaterialReceiptAnalysisRepository {
  Future<MaterialReceiptAnalysisModel> getMaterialReceiptAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  });
}
