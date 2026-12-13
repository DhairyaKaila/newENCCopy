import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/vendor.dart';
import '../cubit/vendor_list_cubit.dart';
import '../cubit/vendor_list_state.dart';
import '../widgets/vendor_skeleton_loader.dart';

class VendorMasterScreen extends StatefulWidget {
  const VendorMasterScreen({super.key});

  @override
  State<VendorMasterScreen> createState() => _VendorMasterScreenState();
}

class _VendorMasterScreenState extends State<VendorMasterScreen> {
  late final VendorListCubit _listCubit;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _isDeleteDialogShown = false;

  @override
  void initState() {
    super.initState();
    _listCubit = Get.find<VendorListCubit>();
    _listCubit.loadVendors();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _listCubit.loadMoreVendors();
    }
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _listCubit.searchVendors(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchDebounce?.cancel();
    _listCubit.searchVendors('');
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VendorListCubit>.value(
      value: _listCubit,
      child: BlocConsumer<VendorListCubit, VendorListState>(
        listener: _handleFeedback,
        builder: (context, state) {
          // Show loading popup during deletion
          if (state.deletingIDs.isNotEmpty && !_isDeleteDialogShown) {
            _isDeleteDialogShown = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const _DeleteLoadingDialog(),
              );
            });
          }
          
          // Close dialog when deletion completes
          if (state.deletingIDs.isEmpty && _isDeleteDialogShown) {
            _isDeleteDialogShown = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pop();
            });
          }
          
          return Scaffold(
            backgroundColor: const Color(0xFFECE8E7),
            appBar: AppBar(
              backgroundColor: const Color(0xFFF8F4F3),
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              elevation: 0,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECE8E7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF14110E),
                    size: 20,
                  ),
                ),
              ),
              centerTitle: true,
              title: Text(
                'Vendor Master',
                style: GoogleFonts.aBeeZee(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14110E),
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _openVendorForm(),
              backgroundColor: const Color(0xFFFFD700),
              child: const Icon(Icons.add, color: Color(0xFF14110E)),
            ),
            body: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildSearchBar(),
                ),
                Expanded(
                  child: BlocBuilder<VendorListCubit, VendorListState>(
                    builder: (context, state) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _buildBody(state),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(VendorListState state) {
    if (state.status == VendorListStatus.loading && state.vendors.isEmpty) {
      return const VendorSkeletonLoader();
    }

    if (state.status == VendorListStatus.failure && state.vendors.isEmpty) {
      return _buildErrorView(
        state.errorMessage ?? 'Failed to fetch vendors. Please try again.',
      );
    }

    if (state.filteredVendors.isEmpty) {
      return _buildEmptyView(
        hasSearchQuery: state.searchQuery.trim().isNotEmpty,
      );
    }

    return RefreshIndicator(
      onRefresh: _listCubit.refresh,
      color: const Color(0xFFFFD700),
      child: _buildVendorList(state),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search vendors by name...',
          hintStyle: GoogleFonts.aBeeZee(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF757575)),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF757575), size: 20),
                onPressed: _clearSearch,
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.aBeeZee(fontSize: 16, color: Colors.grey[700]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _listCubit.loadVendors,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
              foregroundColor: const Color(0xFF14110E),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView({required bool hasSearchQuery}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.store_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            hasSearchQuery ? 'No matching vendors found' : 'No vendors found',
            style: GoogleFonts.aBeeZee(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasSearchQuery ? 'Try searching with different keywords' : 'Add your first vendor to get started',
            style: GoogleFonts.aBeeZee(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorList(VendorListState state) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: state.filteredVendors.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.filteredVendors.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final vendor = state.filteredVendors[index];
        final isDeleting = state.deletingIDs.contains(vendor.vendorID);
        return _buildVendorCard(vendor: vendor, isDeleting: isDeleting);
      },
    );
  }

  Widget _buildVendorCard({required Vendor vendor, required bool isDeleting}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        vendor.vendorName,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: vendor.isActive
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          vendor.isActive ? 'Active' : 'Inactive',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: vendor.isActive ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Column(
              children: <Widget>[
                _buildDetailRow('Contact Person', vendor.contactPerson, Icons.person),
                _buildDetailRow('Contact Number', vendor.contactNumber, Icons.phone),
                _buildDetailRow('Email', vendor.email, Icons.email),
                _buildDetailRow('City', vendor.city, Icons.location_city),
                _buildDetailRow('State', vendor.state, Icons.map),
                _buildDetailRow('GST Number', vendor.gstNumber, Icons.receipt),
                _buildDetailRow('PAN Number', vendor.panNumber, Icons.badge),
                _buildDetailRow('Remarks', vendor.remarks.isEmpty ? 'No remarks' : vendor.remarks, Icons.note),
                _buildDetailRow('Created', _formatDate(vendor.createdDate), Icons.calendar_today),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECE8E7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextButton(
                      onPressed: isDeleting ? null : () => _editVendor(vendor),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(Icons.edit, size: 16, color: Color(0xFF14110E)),
                          const SizedBox(width: 6),
                          Text(
                            'Edit',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14110E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextButton(
                      onPressed: isDeleting ? null : () => _confirmDelete(vendor),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            isDeleting ? Icons.hourglass_top : Icons.delete_outline,
                            size: 16,
                            color: Colors.red,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDeleting ? 'Deleting...' : 'Delete',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFECE8E7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: const Color(0xFF757575),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? 'N/A' : value,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF14110E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) {
      return 'N/A';
    }
    final date = DateTime.tryParse(raw);
    if (date == null) return raw.split('T')[0];
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  Future<void> _openVendorForm({Vendor? vendor}) async {
    await Get.toNamed('/add-vendor', arguments: vendor);
    // Refresh the list when returning from add/edit screen
    _listCubit.refresh();
  }

  Future<void> _editVendor(Vendor vendor) async {
    await _openVendorForm(vendor: vendor);
  }

  Future<void> _confirmDelete(Vendor vendor) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Delete Vendor',
          style: GoogleFonts.aBeeZee(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
        content: Text(
          'Are you sure you want to delete this vendor?',
          style: GoogleFonts.aBeeZee(
            fontSize: 14,
            color: Colors.grey[700],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _listCubit.deleteVendor(vendor.vendorID);
    }
  }

  void _handleFeedback(BuildContext context, VendorListState state) {
    if (state.successMessage != null && state.successMessage!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.successMessage!)),
      );
      _listCubit.clearFeedback();
      return;
    }

    final isInlineFailure =
        state.status == VendorListStatus.failure && state.vendors.isEmpty;

    if (!isInlineFailure &&
        state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
      _listCubit.clearFeedback();
    }
  }
}

class _DeleteLoadingDialog extends StatelessWidget {
  const _DeleteLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
            ),
            SizedBox(height: 16),
            Text(
              'Deleting vendor...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF14110E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
