import '../../data/models/material_receipt_grouped_analysis_model.dart';

abstract class MaterialReceiptGroupedAnalysisRepository {
  Future<MaterialReceiptGroupedAnalysisModel> getMaterialReceiptGroupedAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  });
}
