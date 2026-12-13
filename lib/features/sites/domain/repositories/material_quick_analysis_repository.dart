import '../../data/models/material_quick_analysis_model.dart';

abstract class MaterialQuickAnalysisRepository {
  Future<MaterialQuickAnalysisModel> getQuickAnalysis({required int siteId});
}
