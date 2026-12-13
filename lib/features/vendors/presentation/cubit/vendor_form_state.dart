import 'package:equatable/equatable.dart';

enum VendorFormStatus { initial, submitting, success, failure }

class VendorFormState extends Equatable {
  const VendorFormState({
    this.status = VendorFormStatus.initial,
    this.isEditMode = false,
    this.isActive = true,
    this.errorMessage,
    this.successMessage,
    this.generatedCode = '',
  });

  final VendorFormStatus status;
  final bool isEditMode;
  final bool isActive;
  final String? errorMessage;
  final String? successMessage;
  final String generatedCode;

  VendorFormState copyWith({
    VendorFormStatus? status,
    bool? isEditMode,
    bool? isActive,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    String? generatedCode,
  }) {
    return VendorFormState(
      status: status ?? this.status,
      isEditMode: isEditMode ?? this.isEditMode,
      isActive: isActive ?? this.isActive,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
      generatedCode: generatedCode ?? this.generatedCode,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        isEditMode,
        isActive,
        errorMessage,
        successMessage,
        generatedCode,
      ];
}
