import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/work_type.dart';
import '../../domain/usecases/delete_work_type_usecase.dart';
import '../../domain/usecases/get_work_types_usecase.dart';
import 'work_type_list_state.dart';

class WorkTypeListCubit extends Cubit<WorkTypeListState> {
  WorkTypeListCubit({
    required GetWorkTypesUseCase getWorkTypesUseCase,
    required DeleteWorkTypeUseCase deleteWorkTypeUseCase,
  }) : _getWorkTypesUseCase = getWorkTypesUseCase,
       _deleteWorkTypeUseCase = deleteWorkTypeUseCase,
       super(const WorkTypeListState());

  final GetWorkTypesUseCase _getWorkTypesUseCase;
  final DeleteWorkTypeUseCase _deleteWorkTypeUseCase;

  Future<void> loadWorkTypes({bool forceRefresh = false}) async {
    final hasExistingData = state.workTypes.isNotEmpty;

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
          status: WorkTypeListStatus.loading,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );
    }

    try {
      final records = await _getWorkTypesUseCase();
      emit(
        state.copyWith(
          status: WorkTypeListStatus.success,
          workTypes: records,
          isRefreshing: false,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: hasExistingData
              ? WorkTypeListStatus.success
              : WorkTypeListStatus.failure,
          isRefreshing: false,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> refresh() async {
    await loadWorkTypes(forceRefresh: true);
  }

  void searchWorkTypes(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void upsertWorkType(WorkType workType, {required bool insertAtTop}) {
    final updatedWorkTypes = List<WorkType>.from(state.workTypes);
    final existingIndex = updatedWorkTypes.indexWhere(
      (record) => record.workTypeID == workType.workTypeID,
    );

    if (existingIndex >= 0) {
      updatedWorkTypes[existingIndex] = workType;
    } else if (insertAtTop) {
      updatedWorkTypes.insert(0, workType);
    } else {
      updatedWorkTypes.add(workType);
    }

    emit(
      state.copyWith(
        status: WorkTypeListStatus.success,
        workTypes: updatedWorkTypes,
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> deleteWorkType(int workTypeID) async {
    final deletingIDs = Set<int>.from(state.deletingIDs)..add(workTypeID);
    emit(
      state.copyWith(
        deletingIDs: deletingIDs,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      await _deleteWorkTypeUseCase(workTypeID);
      final remainingWorkTypes = state.workTypes
          .where((workType) => workType.workTypeID != workTypeID)
          .toList(growable: false);

      final updatedDeletingIDs = Set<int>.from(state.deletingIDs)
        ..remove(workTypeID);

      emit(
        state.copyWith(
          status: WorkTypeListStatus.success,
          workTypes: remainingWorkTypes,
          deletingIDs: updatedDeletingIDs,
          successMessage: 'Work Type deleted successfully!',
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      final updatedDeletingIDs = Set<int>.from(state.deletingIDs)
        ..remove(workTypeID);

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
