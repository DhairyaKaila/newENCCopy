import 'package:flutter/material.dart';
import '../../data/models/material_receipt_model.dart';
import '../../data/models/paginated_material_receipt_response.dart';
import '../../data/repositories/material_receipt_repository_impl.dart';
import '../../data/datasources/material_receipt_remote_data_source.dart';
import 'package:http/http.dart' as http';

class MaterialReceiptProvider extends ChangeNotifier {
  final MaterialReceiptRepository _repository;
  
  List<MaterialReceiptModel> receipts = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  String? errorMessage;
  
  int currentPage = 1;
  final int pageSize = 5;
  
  int? siteID;
  String? appliedVendor;
  String? appliedMaterial;
  DateTime? appliedStartDate;
  DateTime? appliedEndDate;
  
  MaterialReceiptProvider({required MaterialReceiptRepository repository})
      : _repository = repository;

  Future<void> loadReceipts({
    bool refresh = false,
    int? siteID,
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (refresh) {
      receipts.clear();
      currentPage = 1;
      hasMore = true;
      errorMessage = null;
    }
    
    if (isLoading || isLoadingMore || !hasMore) return;
    
    if (refresh) {
      isLoading = true;
    } else {
      isLoadingMore = true;
    }
    
    // Update applied filters
    if (siteID != null) this.siteID = siteID;
    if (vendorName != null && vendorName != 'All Vendors') {
      appliedVendor = vendorName;
    } else {
      appliedVendor = null;
    }
    if (materialName != null && materialName != 'All Materials') {
      appliedMaterial = materialName;
    } else {
      appliedMaterial = null;
    }
    appliedStartDate = startDate;
    appliedEndDate = endDate;
    
    notifyListeners();
    
    try {
      final response = await _repository.getMaterialReceipts(
        pageNumber: currentPage,
        pageSize: pageSize,
        siteID: this.siteID,
        vendorName: appliedVendor,
        materialName: appliedMaterial,
        startDate: appliedStartDate,
        endDate: appliedEndDate,
      );
      
      if (refresh) {
        receipts = response.data;
      } else {
        receipts.addAll(response.data);
      }
      
      hasMore = response.hasNext;
      
      if (hasMore) {
        currentPage++;
      }
      
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
      if (refresh) {
        receipts.clear();
      }
    } finally {
      isLoading = false;
      isLoadingMore = false;
      notifyListeners();
    }
  }
  
  void loadMoreReceipts() {
    if (!isLoadingMore && hasMore) {
      loadReceipts();
    }
  }
  
  void clearFilters() {
    appliedVendor = null;
    appliedMaterial = null;
    appliedStartDate = null;
    appliedEndDate = null;
    receipts.clear();
    currentPage = 1;
    hasMore = true;
    errorMessage = null;
    loadReceipts(refresh: true, siteID: siteID);
  }
  
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
  
  List<Map<String, dynamic>> get entries => receipts.map((receipt) => receipt.toEntity().toMap()).toList();
  
  List<MaterialReceiptModel> get filteredReceipts => receipts;
}

