import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/models/material_receipt_grouped_analysis_model.dart';
import '../../domain/repositories/material_receipt_grouped_analysis_repository.dart';

class MaterialReceiptGroupedAnalysisProvider extends ChangeNotifier {
  final MaterialReceiptGroupedAnalysisRepository _repository;

  MaterialReceiptGroupedAnalysisModel? analysisData;
  bool isLoading = false;
  String? errorMessage;

  int? appliedSiteId;
  int? appliedVendorID;
  int? appliedMaterialID;
  String? appliedStartDate;
  String? appliedEndDate;

  MaterialReceiptGroupedAnalysisProvider({required MaterialReceiptGroupedAnalysisRepository repository})
      : _repository = repository;

  Future<void> loadGroupedAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  }) async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;

    // Update applied filters
    appliedSiteId = siteId;
    appliedVendorID = vendorID;
    appliedMaterialID = materialID;
    appliedStartDate = startDate;
    appliedEndDate = endDate;

    notifyListeners();

    try {

      final response = await _repository.getMaterialReceiptGroupedAnalysis(
        siteId: appliedSiteId,
        vendorID: appliedVendorID,
        materialID: appliedMaterialID,
        startDate: appliedStartDate,
        endDate: appliedEndDate,
      );


      analysisData = response;

      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      analysisData = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  void reset() {
    analysisData = null;
    isLoading = false;
    errorMessage = null;
    appliedSiteId = null;
    appliedVendorID = null;
    appliedMaterialID = null;
    appliedStartDate = null;
    appliedEndDate = null;
    notifyListeners();
  }
}
