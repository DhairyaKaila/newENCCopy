import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/core/services/storage_service.dart';

import '../../domain/entities/vendor.dart';
import '../cubit/vendor_form_cubit.dart';
import '../cubit/vendor_form_state.dart';

class AddVendorScreen extends StatefulWidget {
  const AddVendorScreen({super.key});

  @override
  State<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends State<AddVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vendorNameController = TextEditingController();
  final TextEditingController _contactPersonController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _panNoController = TextEditingController();
  final TextEditingController _gstNoController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  late final VendorFormCubit _formCubit;
  Vendor? _editingVendor;

  bool get _isEditMode => _editingVendor != null;

  @override
  void initState() {
    super.initState();
    _formCubit = Get.find<VendorFormCubit>();

    final arguments = Get.arguments;
    if (arguments is Vendor) {
      _editingVendor = arguments;
      _populateFields(_editingVendor!);
    }

    _formCubit.initialize(vendor: _editingVendor);
  }

  void _populateFields(Vendor vendor) {
    _vendorNameController.text = vendor.vendorName;
    _contactPersonController.text = vendor.contactPerson;
    _mobileController.text = vendor.contactNumber;
    _emailController.text = vendor.email;
    _addressController.text = vendor.address;
    _cityController.text = vendor.city;
    _stateController.text = vendor.state;
    _pincodeController.text = vendor.pincode;
    _panNoController.text = vendor.panNumber;
    _gstNoController.text = vendor.gstNumber;
    _remarksController.text = vendor.remarks;
  }

  @override
  void dispose() {
    _vendorNameController.dispose();
    _contactPersonController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _panNoController.dispose();
    _gstNoController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VendorFormCubit>.value(
      value: _formCubit,
      child: BlocConsumer<VendorFormCubit, VendorFormState>(
        listener: _onStateChange,
        builder: (context, state) {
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
                _isEditMode ? 'Edit Vendor' : 'Add Vendor',
                style: GoogleFonts.aBeeZee(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14110E),
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Vendor Name
                    _buildInputField('Vendor Name', _vendorNameController, Icons.store, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Contact Person
                    _buildInputField('Contact Person', _contactPersonController, Icons.person, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Mobile
                    _buildInputField('Mobile', _mobileController, Icons.phone, keyboardType: TextInputType.phone, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Email
                    _buildInputField('Email', _emailController, Icons.email, keyboardType: TextInputType.emailAddress, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // PAN Number
                    _buildInputField('PAN Number', _panNoController, Icons.badge, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // GST Number
                    _buildInputField('GST Number', _gstNoController, Icons.receipt, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Address
                    _buildInputField('Address', _addressController, Icons.location_on, maxLines: 3, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // City
                    _buildInputField('City', _cityController, Icons.location_city, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // State
                    _buildInputField('State', _stateController, Icons.map, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Pincode
                    _buildInputField('Pincode', _pincodeController, Icons.pin, keyboardType: TextInputType.number, isRequired: true),
                    const SizedBox(height: 12),
                    
                    // Remarks
                    _buildInputField('Remarks', _remarksController, Icons.note, maxLines: 3),
                    const SizedBox(height: 12),
                    
                    // Active Status Toggle
                    _buildActiveStatusSwitch(state),
                    
                    const SizedBox(height: 24),
                    
                    // Submit Button
                    _buildSubmitButton(state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, TextInputType? keyboardType, bool isRequired = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              '$label ${isRequired ? '*' : ''}',
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF14110E),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                hintText: 'Enter $label',
                hintStyle: GoogleFonts.aBeeZee(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF9E9E9E),
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEEEA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 16,
                    color: const Color(0xFF757575),
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF14110E),
              ),
              validator: (value) {
                if (isRequired && (value == null || value.trim().isEmpty)) {
                  return 'Please enter $label';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStatusSwitch(VendorFormState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Status',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF14110E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.isActive ? 'Vendor is active' : 'Vendor is inactive',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: state.isActive,
            onChanged: (value) => _formCubit.toggleActive(value),
            activeThumbColor: const Color(0xFFFFD700),
            activeTrackColor: const Color(0xFFFFD700).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(VendorFormState state) {
    final isSubmitting = state.status == VendorFormStatus.submitting;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: const Color(0xFF14110E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: isSubmitting
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF14110E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _isEditMode ? 'Updating...' : 'Adding...',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : Text(
                _isEditMode ? 'Update Vendor' : 'Add Vendor',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final storageService = await StorageService.getInstance();
    final userId = storageService.getInt(AppConstants.userIdKey) ?? 0;

    _formCubit.submit(
      vendorName: _vendorNameController.text,
      vendorCode: '',
      address: _addressController.text,
      city: _cityController.text,
      stateValue: _stateController.text,
      pincode: _pincodeController.text,
      gstNumber: _gstNoController.text,
      panNumber: _panNoController.text,
      contactPerson: _contactPersonController.text,
      contactNumber: _mobileController.text,
      email: _emailController.text,
      remarks: _remarksController.text,
      createdByUserID: userId,
      modifiedByUserID: userId,
      vendorID: _editingVendor?.vendorID,
    );
  }

  void _onStateChange(BuildContext context, VendorFormState state) {
    if (state.status == VendorFormStatus.success) {
      _formCubit.clearFeedback(resetStatus: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.successMessage ?? 'Vendor saved successfully!')),
        );
        Navigator.pop(context, _editingVendor);
      }
    }

    if (state.status == VendorFormStatus.failure &&
        state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      _formCubit.clearFeedback(resetStatus: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    }
  }

}
