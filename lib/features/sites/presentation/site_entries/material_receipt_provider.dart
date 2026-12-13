import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/models/material_receipt_model.dart';
import '../../data/models/material_receipt_detail_model.dart';
import '../../domain/repositories/material_receipt_repository.dart';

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
  
  // Search state
  String currentKeyword = '';
  bool isSearching = false;
  int searchCurrentPage = 1;
  bool hasMoreSearchResults = true;
  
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

      
      
      // Stop pagination if current page >= total pages OR empty list returned
      if (currentPage >= response.totalPages || response.data.isEmpty) {
        hasMore = false;
      } else {
        hasMore = response.hasNext;
        if (hasMore) {
          currentPage++;
        }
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
    if (isSearching) {
      loadMoreSearchResults();
    } else {
      if (!isLoadingMore && hasMore) {
        loadReceipts(
          siteID: siteID,
          vendorName: appliedVendor,
          materialName: appliedMaterial,
          startDate: appliedStartDate,
          endDate: appliedEndDate,
        );
      } else {
      }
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

  Future<void> deleteReceipt(int id) async {
    try {
      
      await _repository.deleteMaterialReceipt(id, siteId: siteID);
      
      // Remove the deleted receipt from the local list
      receipts.removeWhere((receipt) => receipt.materialReceiptID == id);
      
      errorMessage = null;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<MaterialReceiptDetailModel?> getReceiptDetail(int id) async {
    try {
      
      final detail = await _repository.getMaterialReceiptById(id, siteId: siteID);
      
      return detail;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
  
  List<Map<String, dynamic>> get entries => receipts.map((receipt) => receipt.toEntity().toMap()).toList();
  
  List<MaterialReceiptModel> get filteredReceipts => receipts;

  Future<void> searchReceipts({
    required String keyword,
    bool refresh = false,
    int? siteId,
  }) async {
    if (refresh) {
      receipts.clear();
      searchCurrentPage = 1;
      hasMoreSearchResults = true;
      errorMessage = null;
    }
    
    if (isLoading || isLoadingMore || !hasMoreSearchResults) return;
    
    if (refresh) {
      isLoading = true;
      isSearching = true;
    } else {
      isLoadingMore = true;
    }
    
    currentKeyword = keyword;
    notifyListeners();
    
    try {
      
      final response = await _repository.searchMaterialReceipts(
        keyword: currentKeyword,
        pageNumber: searchCurrentPage,
        pageSize: pageSize,
        siteId: siteId,
      );
      
      
      if (refresh) {
        receipts = response.data;
      } else {
        receipts.addAll(response.data);
      }
      
      
      if (searchCurrentPage >= response.totalPages || response.data.isEmpty) {
        hasMoreSearchResults = false;
      } else {
        hasMoreSearchResults = response.hasNext;
        if (hasMoreSearchResults) {
          searchCurrentPage++;
        }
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

  void loadMoreSearchResults() {
    if (!isLoadingMore && hasMoreSearchResults && isSearching) {
      searchReceipts(keyword: currentKeyword, siteId: siteID);
    }
  }

  void clearSearch() {
    currentKeyword = '';
    isSearching = false;
    searchCurrentPage = 1;
    hasMoreSearchResults = true;
    receipts.clear();
    currentPage = 1;
    hasMore = true;
    errorMessage = null;
    loadReceipts(refresh: true, siteID: siteID);
  }
}
