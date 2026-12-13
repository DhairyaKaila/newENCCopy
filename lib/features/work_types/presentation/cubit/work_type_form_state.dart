import 'package:equatable/equatable.dart';

enum WorkTypeFormStatus { initial, submitting, success, failure }

class WorkTypeFormState extends Equatable {
  const WorkTypeFormState({
    this.status = WorkTypeFormStatus.initial,
    this.isEditMode = false,
    this.isActive = true,
    this.generatedCode = '',
    this.errorMessage,
    this.successMessage,
  });

  final WorkTypeFormStatus status;
  final bool isEditMode;
  final bool isActive;
  final String generatedCode;
  final String? errorMessage;
  final String? successMessage;

  WorkTypeFormState copyWith({
    WorkTypeFormStatus? status,
    bool? isEditMode,
    bool? isActive,
    String? generatedCode,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
  }) {
    return WorkTypeFormState(
      status: status ?? this.status,
      isEditMode: isEditMode ?? this.isEditMode,
      isActive: isActive ?? this.isActive,
      generatedCode: generatedCode ?? this.generatedCode,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    isEditMode,
    isActive,
    generatedCode,
    errorMessage,
    successMessage,
  ];
}
