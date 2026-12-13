import '../../domain/repositories/material_quick_analysis_repository.dart';
import '../models/material_quick_analysis_model.dart';
import '../datasources/material_quick_analysis_remote_data_source.dart';

class MaterialQuickAnalysisRepositoryImpl implements MaterialQuickAnalysisRepository {
  final MaterialQuickAnalysisRemoteDataSource remoteDataSource;

  MaterialQuickAnalysisRepositoryImpl({required this.remoteDataSource});

  @override
  Future<MaterialQuickAnalysisModel> getQuickAnalysis({required int siteId}) async {
    return await remoteDataSource.getQuickAnalysis(siteId: siteId);
  }
}
