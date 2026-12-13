import 'package:equatable/equatable.dart';

import '../../domain/entities/vendor.dart';

enum VendorListStatus { initial, loading, success, failure }

class VendorListState extends Equatable {
  const VendorListState({
    this.status = VendorListStatus.initial,
    this.vendors = const <Vendor>[],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.deletingIDs = const <int>{},
    this.isRefreshing = false,
    this.hasNextPage = false,
    this.isLoadingMore = false,
  });

  final VendorListStatus status;
  final List<Vendor> vendors;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final Set<int> deletingIDs;
  final bool isRefreshing;
  final bool hasNextPage;
  final bool isLoadingMore;

  List<Vendor> get filteredVendors {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return vendors;
    }

    return vendors
        .where((vendor) {
          final name = vendor.vendorName.toLowerCase();
          final code = vendor.vendorCode.toLowerCase();
          final contactPerson = vendor.contactPerson.toLowerCase();
          final contactNumber = vendor.contactNumber.toLowerCase();
          final email = vendor.email.toLowerCase();
          return name.contains(query) ||
              code.contains(query) ||
              contactPerson.contains(query) ||
              contactNumber.contains(query) ||
              email.contains(query);
        })
        .toList(growable: false);
  }

  VendorListState copyWith({
    VendorListStatus? status,
    List<Vendor>? vendors,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    Set<int>? deletingIDs,
    bool? isRefreshing,
    bool? hasNextPage,
    bool? isLoadingMore,
  }) {
    return VendorListState(
      status: status ?? this.status,
      vendors: vendors ?? this.vendors,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
      deletingIDs: deletingIDs ?? this.deletingIDs,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        vendors,
        searchQuery,
        errorMessage,
        successMessage,
        deletingIDs.toList(growable: false)..sort(),
        isRefreshing,
        hasNextPage,
        isLoadingMore,
      ];
}
