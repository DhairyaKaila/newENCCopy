import '../../domain/entities/material.dart' as mat;
import '../../../units/presentation/unit_master/unit_master_controller.dart';

enum MaterialFormStatus { initial, loading, submitting, success, failure }

class MaterialFormState {
  final MaterialFormStatus status;
  final String? errorMessage;
  final String? successMessage;
  final List<Unit> units;
  final bool isLoadingUnits;
  final bool isSubmitting;
  final String generatedCode;
  final bool isEditMode;
  final bool isActive;
  final mat.Material? submittedMaterial;

  const MaterialFormState({
    this.status = MaterialFormStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.units = const [],
    this.isLoadingUnits = false,
    this.isSubmitting = false,
    this.generatedCode = '',
    this.isEditMode = false,
    this.isActive = true,
    this.submittedMaterial,
  });

  MaterialFormState copyWith({
    MaterialFormStatus? status,
    String? errorMessage,
    String? successMessage,
    List<Unit>? units,
    bool? isLoadingUnits,
    bool? isSubmitting,
    String? generatedCode,
    bool? isEditMode,
    bool? isActive,
    mat.Material? submittedMaterial,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
  }) {
    return MaterialFormState(
      status: status ?? this.status,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage ? null : (successMessage ?? this.successMessage),
      units: units ?? this.units,
      isLoadingUnits: isLoadingUnits ?? this.isLoadingUnits,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      generatedCode: generatedCode ?? this.generatedCode,
      isEditMode: isEditMode ?? this.isEditMode,
      isActive: isActive ?? this.isActive,
      submittedMaterial: submittedMaterial ?? this.submittedMaterial,
    );
  }
}
