import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/material_receipt_model.dart';
import '../../domain/repositories/material_receipt_repository.dart';
import 'material_receipt_state.dart';

class MaterialReceiptCubit extends Cubit<MaterialReceiptState> {
  final MaterialReceiptRepository repository;
  final int? siteID;

  MaterialReceiptCubit({
    required this.repository,
    this.siteID,
  }) : super(const MaterialReceiptState());

  Future<void> loadReceipts({bool refresh = false}) async {
    if (refresh) {
      emit(state.copyWith(
        status: MaterialReceiptStatus.loading,
        currentPage: 1,
        hasMore: true,
        receipts: [],
        filteredReceipts: [],
        clearFilters: true,
        clearErrorMessage: true,
      ));
    } else if (state.status == MaterialReceiptStatus.loading || 
               state.status == MaterialReceiptStatus.loadingMore) {
      return;
    }

    try {
      final response = await repository.getMaterialReceipts(
        pageNumber: state.currentPage,
        pageSize: state.pageSize,
        siteID: siteID,
        vendorName: state.appliedVendor,
        materialName: state.appliedMaterial,
        startDate: state.appliedStartDate,
        endDate: state.appliedEndDate,
      );

      final newReceipts = response.data.map((model) => model.toEntity()).toList();
      final allReceipts = refresh ? newReceipts : [...state.receipts, ...newReceipts];

      emit(state.copyWith(
        status: MaterialReceiptStatus.success,
        receipts: allReceipts,
        filteredReceipts: _applyFilters(allReceipts),
        hasMore: response.hasNext,
        currentPage: state.currentPage + 1,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialReceiptStatus.failure,
        errorMessage: _normalizeError(e),
      ));
    }
  }

  Future<void> loadMoreReceipts() async {
    if (!state.hasMore || 
        state.status == MaterialReceiptStatus.loading || 
        state.status == MaterialReceiptStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: MaterialReceiptStatus.loadingMore));

    try {
      final response = await repository.getMaterialReceipts(
        pageNumber: state.currentPage,
        pageSize: state.pageSize,
        siteID: siteID,
        vendorName: state.appliedVendor,
        materialName: state.appliedMaterial,
        startDate: state.appliedStartDate,
        endDate: state.appliedEndDate,
      );

      final newReceipts = response.data.map((model) => model.toEntity()).toList();
      final allReceipts = [...state.receipts, ...newReceipts];

      emit(state.copyWith(
        status: MaterialReceiptStatus.success,
        receipts: allReceipts,
        filteredReceipts: _applyFilters(allReceipts),
        hasMore: response.hasNext,
        currentPage: state.currentPage + 1,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialReceiptStatus.success,
        errorMessage: _normalizeError(e),
      ));
    }
  }

  void applyFilters({
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    emit(state.copyWith(
      appliedVendor: vendorName,
      appliedMaterial: materialName,
      appliedStartDate: startDate,
      appliedEndDate: endDate,
      currentPage: 1,
      hasMore: true,
      receipts: [],
      filteredReceipts: [],
    ));
    loadReceipts(refresh: true);
  }

  void clearFilters() {
    emit(state.copyWith(
      clearFilters: true,
      currentPage: 1,
      hasMore: true,
      receipts: [],
      filteredReceipts: [],
    ));
    loadReceipts(refresh: true);
  }

  void searchReceipts(String query) {
    final trimmedQuery = query.trim().toLowerCase();
    emit(state.copyWith(searchQuery: query));

    if (trimmedQuery.isEmpty) {
      emit(state.copyWith(filteredReceipts: state.receipts));
      return;
    }

    final filtered = state.receipts.where((receipt) {
      return receipt.materialName.toLowerCase().contains(trimmedQuery) ||
          receipt.vendorName.toLowerCase().contains(trimmedQuery) ||
          receipt.vehicleNo.toLowerCase().contains(trimmedQuery) ||
          receipt.receivedByPerson.toLowerCase().contains(trimmedQuery);
    }).toList();

    emit(state.copyWith(filteredReceipts: filtered));
  }

  List<MaterialReceiptEntity> _applyFilters(List<MaterialReceiptEntity> receipts) {
    List<MaterialReceiptEntity> filtered = receipts;

    if (state.appliedVendor != null && state.appliedVendor != 'All Vendors') {
      filtered = filtered.where((r) => r.vendorName == state.appliedVendor).toList();
    }

    if (state.appliedMaterial != null && state.appliedMaterial != 'All Materials') {
      filtered = filtered.where((r) => r.materialName == state.appliedMaterial).toList();
    }

    if (state.appliedStartDate != null || state.appliedEndDate != null) {
      filtered = filtered.where((r) {
        final entryDate = DateTime(r.createdAt.year, r.createdAt.month, r.createdAt.day);
        final startDate = state.appliedStartDate != null 
            ? DateTime(state.appliedStartDate!.year, state.appliedStartDate!.month, state.appliedStartDate!.day)
            : null;
        final endDate = state.appliedEndDate != null 
            ? DateTime(state.appliedEndDate!.year, state.appliedEndDate!.month, state.appliedEndDate!.day)
            : null;

        if (startDate != null && entryDate.isBefore(startDate)) return false;
        if (endDate != null && entryDate.isAfter(endDate)) return false;
        return true;
      }).toList();
    }

    return filtered;
  }

  void clearError() {
    emit(state.copyWith(clearErrorMessage: true));
  }

  String _normalizeError(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim().isNotEmpty
        ? raw.trim()
        : 'Something went wrong. Please try again.';
  }
}
