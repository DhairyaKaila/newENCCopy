import '../../domain/repositories/material_receipt_analysis_repository.dart';
import '../models/material_receipt_analysis_model.dart';
import '../datasources/material_receipt_analysis_remote_data_source.dart';

class MaterialReceiptAnalysisRepositoryImpl implements MaterialReceiptAnalysisRepository {
  final MaterialReceiptAnalysisRemoteDataSource remoteDataSource;

  MaterialReceiptAnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<MaterialReceiptAnalysisModel> getMaterialReceiptAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  }) async {
    return await remoteDataSource.getMaterialReceiptAnalysis(
      siteId: siteId,
      vendorID: vendorID,
      materialID: materialID,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
