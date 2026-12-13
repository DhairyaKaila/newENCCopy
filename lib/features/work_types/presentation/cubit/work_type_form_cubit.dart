import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/work_type.dart';
import '../../domain/usecases/add_work_type_usecase.dart';
import '../../domain/usecases/update_work_type_usecase.dart';
import '../../domain/utils/work_type_code_generator.dart';
import 'work_type_form_state.dart';

class WorkTypeFormCubit extends Cubit<WorkTypeFormState> {
  WorkTypeFormCubit({
    required AddWorkTypeUseCase addWorkTypeUseCase,
    required UpdateWorkTypeUseCase updateWorkTypeUseCase,
  }) : _addWorkTypeUseCase = addWorkTypeUseCase,
       _updateWorkTypeUseCase = updateWorkTypeUseCase,
       super(const WorkTypeFormState());

  final AddWorkTypeUseCase _addWorkTypeUseCase;
  final UpdateWorkTypeUseCase _updateWorkTypeUseCase;

  void initialize({WorkType? workType}) {
    if (workType == null) {
      emit(
        const WorkTypeFormState(
          status: WorkTypeFormStatus.initial,
          isEditMode: false,
          isActive: true,
          generatedCode: '',
        ),
      );
      return;
    }

    emit(
      WorkTypeFormState(
        status: WorkTypeFormStatus.initial,
        isEditMode: true,
        isActive: workType.isActive,
        generatedCode: workType.workTypeCode,
      ),
    );
  }

  void onNameChanged(String name) {
    final shouldPreserveExistingCode =
        state.isEditMode && state.generatedCode.trim().isNotEmpty;
    if (shouldPreserveExistingCode) {
      return;
    }

    final generatedCode = WorkTypeCodeGenerator.generate(name);
    emit(state.copyWith(generatedCode: generatedCode));
  }

  void toggleActive(bool value) {
    emit(state.copyWith(isActive: value));
  }

  Future<void> submit({
    required String workTypeName,
    required String description,
    int? workTypeID,
  }) async {
    final normalizedName = workTypeName.trim();
    final normalizedDescription = description.trim();
    final resolvedCode = state.generatedCode.trim().isNotEmpty
        ? state.generatedCode.trim()
        : WorkTypeCodeGenerator.generate(normalizedName);

    if (normalizedName.isEmpty) {
      emit(
        state.copyWith(
          status: WorkTypeFormStatus.failure,
          errorMessage: 'Please enter work type name.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: WorkTypeFormStatus.submitting,
        clearErrorMessage: true,
        clearSuccessMessage: true,
        generatedCode: resolvedCode,
      ),
    );

    try {
      if (state.isEditMode) {
        if (workTypeID == null || workTypeID <= 0) {
          throw Exception('Invalid work type selected for update.');
        }

        await _updateWorkTypeUseCase(
          UpdateWorkTypeParams(
            workTypeID: workTypeID,
            workTypeName: normalizedName,
            description: normalizedDescription,
            isActive: state.isActive,
            workTypeCode: resolvedCode,
          ),
        );

        emit(
          state.copyWith(
            status: WorkTypeFormStatus.success,
            successMessage: 'Work Type updated successfully!',
            clearErrorMessage: true,
          ),
        );
      } else {
        await _addWorkTypeUseCase(
          AddWorkTypeParams(
            workTypeName: normalizedName,
            description: normalizedDescription,
            workTypeCode: resolvedCode,
          ),
        );

        emit(
          state.copyWith(
            status: WorkTypeFormStatus.success,
            successMessage: 'Work Type added successfully!',
            clearErrorMessage: true,
          ),
        );
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: WorkTypeFormStatus.failure,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  void clearFeedback({bool resetStatus = false}) {
    emit(
      state.copyWith(
        status: resetStatus ? WorkTypeFormStatus.initial : null,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );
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
