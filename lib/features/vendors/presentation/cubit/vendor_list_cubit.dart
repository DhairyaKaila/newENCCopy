import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor.dart';
import '../../domain/usecases/delete_vendor_usecase.dart';
import '../../domain/usecases/get_vendors_usecase.dart';
import 'vendor_list_state.dart';

class VendorListCubit extends Cubit<VendorListState> {
  VendorListCubit({
    required GetVendorsUseCase getVendorsUseCase,
    required DeleteVendorUseCase deleteVendorUseCase,
  }) : _getVendorsUseCase = getVendorsUseCase,
       _deleteVendorUseCase = deleteVendorUseCase,
       super(const VendorListState());

  final GetVendorsUseCase _getVendorsUseCase;
  final DeleteVendorUseCase _deleteVendorUseCase;

  int _currentPage = 0;
  String _searchText = '';

  Future<void> loadVendors({bool forceRefresh = false}) async {
    _currentPage = 0;
    final hasExistingData = state.vendors.isNotEmpty;

    if (hasExistingData && forceRefresh) {
      emit(
        state.copyWith(
          isRefreshing: true,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: VendorListStatus.loading,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );
    }

    try {
      final page = await _getVendorsUseCase(pageNumber: 1, searchText: _searchText);
      _currentPage = 1;
      emit(
        state.copyWith(
          status: VendorListStatus.success,
          vendors: page.items,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          isRefreshing: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: hasExistingData
              ? VendorListStatus.success
              : VendorListStatus.failure,
          isRefreshing: false,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> refresh() async {
    await loadVendors(forceRefresh: true);
  }

  Future<void> loadMoreVendors() async {
    if (state.isLoadingMore || !state.hasNextPage) return;

    emit(state.copyWith(isLoadingMore: true));

    try {
      final nextPage = _currentPage + 1;
      final page = await _getVendorsUseCase(pageNumber: nextPage, searchText: _searchText);
      _currentPage = nextPage;

      emit(
        state.copyWith(
          vendors: [...state.vendors, ...page.items],
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> searchVendors(String query) async {
    _searchText = query.trim();
    _currentPage = 0;

    emit(
      state.copyWith(
        status: VendorListStatus.loading,
        vendors: const <Vendor>[],
        searchQuery: query,
        hasNextPage: false,
        isLoadingMore: false,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      final page = await _getVendorsUseCase(pageNumber: 1, searchText: _searchText);
      _currentPage = 1;

      emit(
        state.copyWith(
          status: VendorListStatus.success,
          vendors: page.items,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: VendorListStatus.failure,
          vendors: const <Vendor>[],
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  void upsertVendor(Vendor vendor, {required bool insertAtTop}) {
    final updatedVendors = List<Vendor>.from(state.vendors);
    final existingIndex = updatedVendors.indexWhere(
      (record) => record.vendorID == vendor.vendorID,
    );

    if (existingIndex >= 0) {
      updatedVendors[existingIndex] = vendor;
    } else if (insertAtTop) {
      updatedVendors.insert(0, vendor);
    } else {
      updatedVendors.add(vendor);
    }

    emit(
      state.copyWith(
        status: VendorListStatus.success,
        vendors: updatedVendors,
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> deleteVendor(int vendorID) async {
    final deletingIDs = Set<int>.from(state.deletingIDs)..add(vendorID);
    emit(
      state.copyWith(
        deletingIDs: deletingIDs,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      await _deleteVendorUseCase(vendorID);
      final remainingVendors = state.vendors
          .where((vendor) => vendor.vendorID != vendorID)
          .toList(growable: false);

      final updatedDeletingIDs = Set<int>.from(state.deletingIDs)
        ..remove(vendorID);

      emit(
        state.copyWith(
          status: VendorListStatus.success,
          vendors: remainingVendors,
          deletingIDs: updatedDeletingIDs,
          successMessage: 'Vendor deleted successfully!',
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      final updatedDeletingIDs = Set<int>.from(state.deletingIDs)
        ..remove(vendorID);

      emit(
        state.copyWith(
          deletingIDs: updatedDeletingIDs,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  void clearFeedback() {
    emit(state.copyWith(clearErrorMessage: true, clearSuccessMessage: true));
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
