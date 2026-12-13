import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/models/material_receipt_analysis_model.dart';
import '../../domain/repositories/material_receipt_analysis_repository.dart';

class MaterialReceiptAnalysisProvider extends ChangeNotifier {
  final MaterialReceiptAnalysisRepository _repository;

  MaterialReceiptAnalysisModel? analysisData;
  bool isLoading = false;
  String? errorMessage;

  int? appliedSiteId;
  int? appliedVendorID;
  int? appliedMaterialID;
  String? appliedStartDate;
  String? appliedEndDate;

  // Search state
  String currentSearchQuery = '';
  List<MaterialReceiptAnalysisItem> filteredData = [];

  MaterialReceiptAnalysisProvider({required MaterialReceiptAnalysisRepository repository})
      : _repository = repository;

  Future<void> loadAnalysis({
    required int? siteId,
    int? vendorID,
    int? materialID,
    String? startDate,
    String? endDate,
  }) async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;
    filteredData.clear();

    // Update applied filters
    appliedSiteId = siteId;
    appliedVendorID = vendorID;
    appliedMaterialID = materialID;
    appliedStartDate = startDate;
    appliedEndDate = endDate;

    notifyListeners();

    try {

      final response = await _repository.getMaterialReceiptAnalysis(
        siteId: appliedSiteId,
        vendorID: appliedVendorID,
        materialID: appliedMaterialID,
        startDate: appliedStartDate,
        endDate: appliedEndDate,
      );


      analysisData = response;
      filteredData = response.data;


      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      analysisData = null;
      filteredData.clear();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void searchAnalysis(String query) {

    currentSearchQuery = query.toLowerCase();

    if (query.isEmpty) {
      filteredData = analysisData?.data ?? [];
    } else {
      filteredData = analysisData?.data.where((item) {
        return item.materialName.toLowerCase().contains(currentSearchQuery) ||
               item.vendorName.toLowerCase().contains(currentSearchQuery) ||
               item.receiptNumber.toLowerCase().contains(currentSearchQuery);
      }).toList() ?? [];
    }

    notifyListeners();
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
    currentSearchQuery = '';
    filteredData.clear();
    notifyListeners();
  }
}
