import '../../domain/repositories/material_receipt_grouped_analysis_repository.dart';
import '../models/material_receipt_grouped_analysis_model.dart';
import '../datasources/material_receipt_grouped_analysis_remote_data_source.dart';

class MaterialReceiptGroupedAnalysisRepositoryImpl implements MaterialReceiptGroupedAnalysisRepository {
  final MaterialReceiptGroupedAnalysisRemoteDataSource remoteDataSource;

  MaterialReceiptGroupedAnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<MaterialReceiptGroupedAnalysisModel> getMaterialReceiptGroupedAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  }) async {
    return await remoteDataSource.getMaterialReceiptGroupedAnalysis(
      siteId: siteId,
      vendorID: vendorID,
      materialID: materialID,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
