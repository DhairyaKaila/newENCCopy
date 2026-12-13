import '../../data/models/material_receipt_model.dart';

enum MaterialReceiptStatus {
  initial,
  loading,
  loadingMore,
  success,
  failure,
}

class MaterialReceiptState {
  final MaterialReceiptStatus status;
  final List<MaterialReceiptEntity> receipts;
  final List<MaterialReceiptEntity> filteredReceipts;
  final String? errorMessage;
  final int currentPage;
  final int pageSize;
  final bool hasMore;
  final String? searchQuery;
  final String? appliedVendor;
  final String? appliedMaterial;
  final DateTime? appliedStartDate;
  final DateTime? appliedEndDate;

  const MaterialReceiptState({
    this.status = MaterialReceiptStatus.initial,
    this.receipts = const [],
    this.filteredReceipts = const [],
    this.errorMessage,
    this.currentPage = 1,
    this.pageSize = 5,
    this.hasMore = true,
    this.searchQuery,
    this.appliedVendor,
    this.appliedMaterial,
    this.appliedStartDate,
    this.appliedEndDate,
  });

  MaterialReceiptState copyWith({
    MaterialReceiptStatus? status,
    List<MaterialReceiptEntity>? receipts,
    List<MaterialReceiptEntity>? filteredReceipts,
    String? errorMessage,
    int? currentPage,
    int? pageSize,
    bool? hasMore,
    String? searchQuery,
    String? appliedVendor,
    String? appliedMaterial,
    DateTime? appliedStartDate,
    DateTime? appliedEndDate,
    bool clearErrorMessage = false,
    bool clearFilters = false,
  }) {
    return MaterialReceiptState(
      status: status ?? this.status,
      receipts: receipts ?? this.receipts,
      filteredReceipts: filteredReceipts ?? this.filteredReceipts,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      appliedVendor: clearFilters ? null : (appliedVendor ?? this.appliedVendor),
      appliedMaterial: clearFilters ? null : (appliedMaterial ?? this.appliedMaterial),
      appliedStartDate: clearFilters ? null : (appliedStartDate ?? this.appliedStartDate),
      appliedEndDate: clearFilters ? null : (appliedEndDate ?? this.appliedEndDate),
    );
  }
}
