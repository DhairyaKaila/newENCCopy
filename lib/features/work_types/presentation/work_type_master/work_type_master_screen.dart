import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/work_type.dart';
import '../cubit/work_type_list_cubit.dart';
import '../cubit/work_type_list_state.dart';
import '../widgets/work_type_skeleton_loader.dart';

class WorkTypeMasterScreen extends StatefulWidget {
  const WorkTypeMasterScreen({super.key});

  @override
  State<WorkTypeMasterScreen> createState() => _WorkTypeMasterScreenState();
}

class _WorkTypeMasterScreenState extends State<WorkTypeMasterScreen> {
  late final WorkTypeListCubit _listCubit;
  bool _isDeleteDialogShown = false;

  @override
  void initState() {
    super.initState();
    _listCubit = Get.find<WorkTypeListCubit>();
    _listCubit.loadWorkTypes();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WorkTypeListCubit>.value(
      value: _listCubit,
      child: BlocConsumer<WorkTypeListCubit, WorkTypeListState>(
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
            backgroundColor: const Color(0xFFFAFAFA),
            appBar: AppBar(
              backgroundColor: const Color(0xFFFFFFFF),
              elevation: 0,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEEEA),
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
                'Work Type Master',
                style: GoogleFonts.aBeeZee(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14110E),
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _openWorkTypeForm(),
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
                  child: BlocBuilder<WorkTypeListCubit, WorkTypeListState>(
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

  Widget _buildBody(WorkTypeListState state) {
    if (state.status == WorkTypeListStatus.loading && state.workTypes.isEmpty) {
      return const WorkTypeSkeletonLoader();
    }

    if (state.status == WorkTypeListStatus.failure && state.workTypes.isEmpty) {
      return _buildErrorView(
        state.errorMessage ?? 'Failed to fetch work types. Please try again.',
      );
    }

    if (state.filteredWorkTypes.isEmpty) {
      return _buildEmptyView(
        hasSearchQuery: state.searchQuery.trim().isNotEmpty,
      );
    }

    return _buildWorkTypeList(state);
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: TextField(
        onChanged: _listCubit.searchWorkTypes,
        decoration: InputDecoration(
          hintText: 'Search work types by name...',
          hintStyle: GoogleFonts.aBeeZee(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF757575)),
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
            onPressed: _listCubit.loadWorkTypes,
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
          const Icon(Icons.work_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            hasSearchQuery
                ? 'No matching work types found'
                : 'No work types found',
            style: GoogleFonts.aBeeZee(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasSearchQuery
                ? 'Try searching with a different name'
                : 'Add your first work type to get started',
            style: GoogleFonts.aBeeZee(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkTypeList(WorkTypeListState state) {
    return ListView.builder(
      itemCount: state.filteredWorkTypes.length,
      itemBuilder: (context, index) {
        final workType = state.filteredWorkTypes[index];
        final isDeleting = state.deletingIDs.contains(workType.workTypeID);
        return _buildWorkTypeCard(workType: workType, isDeleting: isDeleting);
      },
    );
  }

  Widget _buildWorkTypeCard({
    required WorkType workType,
    required bool isDeleting,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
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
                        workType.workTypeName,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEEEA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          workType.workTypeCode.isNotEmpty
                              ? workType.workTypeCode
                              : 'No Code',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF757575),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: workType.isActive
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: workType.isActive
                          ? Colors.green.withValues(alpha: 0.5)
                          : Colors.red.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    workType.isActive ? 'Active' : 'Inactive',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: workType.isActive ? Colors.green : Colors.red,
                    ),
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
            Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEEEA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.note,
                    size: 16,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      workType.description.isNotEmpty
                          ? workType.description
                          : 'No description',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEEEA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Created',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(workType.createdDate),
                      style: GoogleFonts.aBeeZee(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFEEEA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextButton(
                      onPressed: isDeleting
                          ? null
                          : () => _openWorkTypeForm(workType: workType),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.edit,
                            size: 16,
                            color: Color(0xFF14110E),
                          ),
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
                      onPressed: isDeleting
                          ? null
                          : () => _confirmDelete(workType),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            isDeleting
                                ? Icons.hourglass_top
                                : Icons.delete_outline,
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

  Future<void> _openWorkTypeForm({WorkType? workType}) async {
    final isCreating = workType == null;
    final result = await Get.toNamed('/add-work-type', arguments: workType);

    if (result is WorkType) {
      _listCubit.upsertWorkType(result, insertAtTop: isCreating);
      _showSnackBar(
        'Success',
        isCreating
            ? 'Work Type added successfully!'
            : 'Work Type updated successfully!',
        isError: false,
      );
      unawaited(_listCubit.refresh());
      return;
    }

    if (result == true) {
      await _listCubit.loadWorkTypes();
    }
  }

  void _handleFeedback(BuildContext context, WorkTypeListState state) {
    if (state.successMessage != null && state.successMessage!.isNotEmpty) {
      _showSnackBar('Success', state.successMessage!, isError: false);
      _listCubit.clearFeedback();
      return;
    }

    final isInlineFailure =
        state.status == WorkTypeListStatus.failure && state.workTypes.isEmpty;

    if (!isInlineFailure &&
        state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      _showSnackBar('Error', state.errorMessage!, isError: true);
      _listCubit.clearFeedback();
    }
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) {
      return 'N/A';
    }
    return raw.split('T')[0];
  }

  void _showSnackBar(String title, String message, {required bool isError}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: isError ? Colors.red[400] : Colors.green[400],
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
    );
  }

  Future<void> _confirmDelete(WorkType workType) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Delete Work Type',
          style: GoogleFonts.aBeeZee(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
        content: Text(
          'Are you sure you want to delete this work type?',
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
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'Delete',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _listCubit.deleteWorkType(workType.workTypeID);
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
              'Deleting work type...',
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
