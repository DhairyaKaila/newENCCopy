import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vendor.dart';
import '../../domain/usecases/add_vendor_usecase.dart';
import '../../domain/usecases/update_vendor_usecase.dart';
import 'vendor_form_state.dart';

class VendorFormCubit extends Cubit<VendorFormState> {
  VendorFormCubit({
    required AddVendorUseCase addVendorUseCase,
    required UpdateVendorUseCase updateVendorUseCase,
  }) : _addVendorUseCase = addVendorUseCase,
       _updateVendorUseCase = updateVendorUseCase,
       super(const VendorFormState());

  final AddVendorUseCase _addVendorUseCase;
  final UpdateVendorUseCase _updateVendorUseCase;

  void initialize({Vendor? vendor}) {
    if (vendor == null) {
      emit(
        const VendorFormState(
          status: VendorFormStatus.initial,
          isEditMode: false,
          isActive: true,
        ),
      );
      return;
    }

    emit(
      VendorFormState(
        status: VendorFormStatus.initial,
        isEditMode: true,
        isActive: vendor.isActive,
      ),
    );
  }

  void toggleActive(bool value) {
    emit(state.copyWith(isActive: value));
  }

  Future<void> submit({
    required String vendorName,
    required String vendorCode,
    required String address,
    required String city,
    required String stateValue,
    required String pincode,
    required String gstNumber,
    required String panNumber,
    required String contactPerson,
    required String contactNumber,
    required String email,
    String remarks = '',
    required int createdByUserID,
    required int modifiedByUserID,
    int? vendorID,
  }) async {
    final normalizedName = vendorName.trim();
    final normalizedAddress = address.trim();
    final normalizedCity = city.trim();
    final normalizedState = stateValue.trim();
    final normalizedPincode = pincode.trim();
    final normalizedGstNumber = gstNumber.trim();
    final normalizedPanNumber = panNumber.trim();
    final normalizedContactPerson = contactPerson.trim();
    final normalizedContactNumber = contactNumber.trim();
    final normalizedEmail = email.trim();
    final normalizedRemarks = remarks.trim();

    if (normalizedName.isEmpty) {
      emit(
        state.copyWith(
          status: VendorFormStatus.failure,
          errorMessage: 'Please enter vendor name.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    if (normalizedEmail.isNotEmpty && !isValidEmail(normalizedEmail)) {
      emit(
        state.copyWith(
          status: VendorFormStatus.failure,
          errorMessage: 'Please enter a valid email address.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    if (normalizedContactNumber.isNotEmpty && !isValidMobile(normalizedContactNumber)) {
      emit(
        state.copyWith(
          status: VendorFormStatus.failure,
          errorMessage: 'Please enter a valid 10-digit mobile number.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: VendorFormStatus.submitting,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      if (state.isEditMode) {
        if (vendorID == null || vendorID <= 0) {
          throw Exception('Invalid vendor selected for update.');
        }

        await _updateVendorUseCase(
          UpdateVendorParams(
            vendorID: vendorID,
            vendorName: normalizedName,
            vendorCode: vendorCode,
            address: normalizedAddress,
            city: normalizedCity,
            state: normalizedState,
            pincode: normalizedPincode,
            gstNumber: normalizedGstNumber,
            panNumber: normalizedPanNumber,
            contactPerson: normalizedContactPerson,
            contactNumber: normalizedContactNumber,
            email: normalizedEmail,
            remarks: normalizedRemarks,
            isActive: state.isActive,
            modifiedByUserID: modifiedByUserID,
          ),
        );

        emit(
          state.copyWith(
            status: VendorFormStatus.success,
            successMessage: 'Vendor updated successfully!',
            clearErrorMessage: true,
          ),
        );
      } else {
        await _addVendorUseCase(
          AddVendorParams(
            vendorName: normalizedName,
            vendorCode: vendorCode,
            address: normalizedAddress,
            city: normalizedCity,
            state: normalizedState,
            pincode: normalizedPincode,
            gstNumber: normalizedGstNumber,
            panNumber: normalizedPanNumber,
            contactPerson: normalizedContactPerson,
            contactNumber: normalizedContactNumber,
            email: normalizedEmail,
            remarks: normalizedRemarks,
            isActive: state.isActive,
            createdByUserID: createdByUserID,
            modifiedByUserID: modifiedByUserID,
          ),
        );

        emit(
          state.copyWith(
            status: VendorFormStatus.success,
            successMessage: 'Vendor added successfully!',
            clearErrorMessage: true,
          ),
        );
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: VendorFormStatus.failure,
          errorMessage: _normalizeError(error),
          clearSuccessMessage: true,
        ),
      );
    }
  }

  void clearFeedback({bool resetStatus = false}) {
    emit(
      state.copyWith(
        status: resetStatus ? VendorFormStatus.initial : null,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );
  }

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  bool isValidMobile(String mobile) {
    final mobileRegex = RegExp(r'^[0-9]{10}$');
    return mobileRegex.hasMatch(mobile);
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
