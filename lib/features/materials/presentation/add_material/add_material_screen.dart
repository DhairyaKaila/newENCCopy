import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:enc/core/services/storage_service.dart';
import 'package:enc/app/constants/app_constants.dart';
import '../cubit/material_form_cubit.dart';
import '../cubit/material_form_state.dart';
import '../../data/datasources/material_remote_data_source.dart';
import '../../domain/entities/material.dart' as mat;

class AddMaterialScreen extends StatefulWidget {
  const AddMaterialScreen({super.key});

  @override
  State<AddMaterialScreen> createState() => _AddMaterialScreenState();
}

class _AddMaterialScreenState extends State<AddMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _materialNameController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  late final MaterialFormCubit _formCubit;
  mat.Material? _editingMaterial;

  bool get _isEditMode => _editingMaterial != null;

  @override
  void initState() {
    super.initState();
    _formCubit = Get.find<MaterialFormCubit>();

    final arguments = Get.arguments;
    if (arguments is mat.Material) {
      _editingMaterial = arguments;
      _materialNameController.text = arguments.materialName;
      _remarksController.text = arguments.description;
    }

    _formCubit.initialize(_editingMaterial);
  }

  @override
  void dispose() {
    _materialNameController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MaterialFormCubit>.value(
      value: _formCubit,
      child: BlocConsumer<MaterialFormCubit, MaterialFormState>(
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
                _isEditMode ? 'Edit Material' : 'Add Material',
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
                    _buildInputField('Material Name', _materialNameController, Icons.inventory_2_outlined),
                    const SizedBox(height: 12),
                    _buildInputField('Remarks', _remarksController, Icons.note_outlined, maxLines: 3, isOptional: true),
                    const SizedBox(height: 12),
                    _buildActiveStatusSwitch(state),
                    const SizedBox(height: 24),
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

  void _onStateChange(BuildContext context, MaterialFormState state) {
    if (state.status == MaterialFormStatus.success) {
      _formCubit.clearFeedback(resetStatus: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.successMessage ?? 'Material added successfully!')),
        );
        Navigator.pop(context, state.submittedMaterial);
      }
    }

    if (state.status == MaterialFormStatus.failure &&
        state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      _formCubit.clearFeedback(resetStatus: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    }
  }


  Widget _buildGeneratedCodeTile(String code) {
    final displayCode = code.trim().isNotEmpty ? code.trim() : 'Auto-generated';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.qr_code_2_outlined,
              color: Color(0xFF14110E),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Material Code',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    color: const Color(0xFF6A6A6A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayCode,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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

  Widget _buildInputField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, bool isOptional = false}) {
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
              label,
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
                  child: Icon(icon, size: 16, color: const Color(0xFF757575)),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF14110E),
              ),
              validator: isOptional ? null : (value) {
                if (value == null || value.trim().isEmpty) {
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

  Widget _buildActiveStatusSwitch(MaterialFormState state) {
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
                  state.isActive ? 'Material is active' : 'Material is inactive',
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
            activeColor: const Color(0xFFFFD700),
            activeTrackColor: const Color(0xFFFFD700).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildDisabledDropdown(String label, String message) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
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
              label,
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              message,
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Colors.grey[500],
              ),
            ),
          ),
        ],
      ),
    );
  }




  Widget _buildSubmitButton(MaterialFormState state) {
    final isSubmitting = state.isSubmitting;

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
                _isEditMode ? 'Update Material' : 'Add Material',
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
      materialID: _editingMaterial?.materialID,
      materialName: _materialNameController.text.trim(),
      materialCode: '',
      description: _remarksController.text.trim(),
      category: '',
      createdByUserID: userId,
      modifiedByUserID: userId,
    );
  }
}
