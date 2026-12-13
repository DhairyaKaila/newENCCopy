import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/material.dart' as mat;
import '../../domain/usecases/add_material_usecase.dart';
import '../../domain/usecases/update_material_usecase.dart';
import '../../domain/usecases/get_units_usecase.dart';
import 'material_form_state.dart';

class MaterialFormCubit extends Cubit<MaterialFormState> {
  final AddMaterialUseCase addMaterialUseCase;
  final UpdateMaterialUseCase updateMaterialUseCase;
  final GetUnitsUseCase getUnitsUseCase;

  MaterialFormCubit({
    required this.addMaterialUseCase,
    required this.updateMaterialUseCase,
    required this.getUnitsUseCase,
  }) : super(const MaterialFormState());

  Future<void> loadDropdownData() async {
    emit(state.copyWith(
      isLoadingUnits: true,
    ));

    try {
      final units = await getUnitsUseCase();

      emit(state.copyWith(
        status: MaterialFormStatus.initial,
        units: units,
        isLoadingUnits: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MaterialFormStatus.failure,
        errorMessage: _normalizeError(e),
        isLoadingUnits: false,
      ));
    }
  }

  Future<void> submit({
    required int? materialID,
    required String materialName,
    required String materialCode,
    required String description,
    required String category,
    required int createdByUserID,
    required int modifiedByUserID,
  }) async {
    final normalizedName = materialName.trim();
    final normalizedDescription = description.trim();
    final normalizedCategory = category.trim();

    if (normalizedName.isEmpty) {
      emit(state.copyWith(
        status: MaterialFormStatus.failure,
        errorMessage: 'Please enter material name.',
        clearSuccessMessage: true,
      ));
      return;
    }

    emit(state.copyWith(
      status: MaterialFormStatus.submitting,
      isSubmitting: true,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));

    try {

      mat.Material material;

      if (state.isEditMode && materialID != null) {
        material = await updateMaterialUseCase(
          UpdateMaterialParams(
            materialID: materialID,
            materialName: normalizedName,
            materialCode: materialCode,
            description: normalizedDescription,
            category: normalizedCategory,
            isActive: state.isActive,
            modifiedByUserID: modifiedByUserID,
          ),
        );
      } else {
        material = await addMaterialUseCase(
          AddMaterialParams(
            materialName: normalizedName,
            materialCode: materialCode,
            description: normalizedDescription,
            category: normalizedCategory,
            isActive: state.isActive,
            createdByUserID: createdByUserID,
            modifiedByUserID: modifiedByUserID,
          ),
        );
      }


      emit(state.copyWith(
        status: MaterialFormStatus.success,
        successMessage: state.isEditMode ? 'Material updated successfully!' : 'Material added successfully!',
        isSubmitting: false,
        clearErrorMessage: true,
        submittedMaterial: material,
      ));
    } catch (e) {

      emit(state.copyWith(
        status: MaterialFormStatus.failure,
        errorMessage: _normalizeError(e),
        isSubmitting: false,
        clearSuccessMessage: true,
      ));
    }
  }

  void initialize(mat.Material? material) {
    if (material != null) {
      emit(state.copyWith(
        isEditMode: true,
        generatedCode: material.materialCode,
        isActive: material.isActive,
      ));
    }
  }

  void toggleActive(bool value) {
    emit(state.copyWith(isActive: value));
  }

  void clearFeedback({bool resetStatus = false}) {
    emit(state.copyWith(
      status: resetStatus ? MaterialFormStatus.initial : null,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    ));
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
