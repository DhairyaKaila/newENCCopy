import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/work_type.dart';
import '../../domain/utils/work_type_code_generator.dart';
import '../cubit/work_type_form_cubit.dart';
import '../cubit/work_type_form_state.dart';

class AddWorkTypeScreen extends StatefulWidget {
  const AddWorkTypeScreen({super.key});

  @override
  State<AddWorkTypeScreen> createState() => _AddWorkTypeScreenState();
}

class _AddWorkTypeScreenState extends State<AddWorkTypeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _workTypeNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  late final WorkTypeFormCubit _formCubit;
  WorkType? _editingWorkType;

  bool get _isEditMode => _editingWorkType != null;

  @override
  void initState() {
    super.initState();
    _formCubit = Get.find<WorkTypeFormCubit>();

    final arguments = Get.arguments;
    if (arguments is WorkType) {
      _editingWorkType = arguments;
      _workTypeNameController.text = arguments.workTypeName;
      _descriptionController.text = arguments.description;
    }

    _formCubit.initialize(workType: _editingWorkType);
    _workTypeNameController.addListener(_handleNameChange);
    if (!_isEditMode) {
      _formCubit.onNameChanged(_workTypeNameController.text);
    }
  }

  @override
  void dispose() {
    _workTypeNameController.removeListener(_handleNameChange);
    _workTypeNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleNameChange() {
    _formCubit.onNameChanged(_workTypeNameController.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WorkTypeFormCubit>.value(
      value: _formCubit,
      child: BlocConsumer<WorkTypeFormCubit, WorkTypeFormState>(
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
                _isEditMode ? 'Edit Work Type' : 'Add Work Type',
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
                  children: <Widget>[
                    _buildInputField(
                      label: 'Work Type Name',
                      controller: _workTypeNameController,
                      icon: Icons.work_outline,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter work type name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildInputField(
                      label: 'Description',
                      controller: _descriptionController,
                      icon: Icons.description_outlined,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 12),
                    _buildGeneratedCodeTile(state.generatedCode),
                    if (_isEditMode) ...<Widget>[
                      const SizedBox(height: 12),
                      _buildActiveToggle(state),
                    ],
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
        children: <Widget>[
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
              children: <Widget>[
                Text(
                  'Work Type Code',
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

  Widget _buildActiveToggle(WorkTypeFormState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: <Widget>[
          Text(
            'Active Status',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF14110E),
            ),
          ),
          const Spacer(),
          Switch(
            value: state.isActive,
            activeThumbColor: const Color(0xFF14110E),
            activeTrackColor: const Color(0xFFFFD700),
            onChanged: (value) => _formCubit.toggleActive(value),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0).withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF14110E),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller,
              maxLines: maxLines,
              validator: validator,
              textInputAction: maxLines > 1
                  ? TextInputAction.newline
                  : TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'Enter $label',
                hintStyle: GoogleFonts.aBeeZee(
                  fontSize: 13,
                  color: const Color(0xFF9E9E9E),
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.only(right: 10),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton(WorkTypeFormState state) {
    final isSubmitting = state.status == WorkTypeFormStatus.submitting;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: const Color(0xFF14110E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: isSubmitting
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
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
                    _isEditMode ? 'Updating...' : 'Saving...',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : Text(
                _isEditMode ? 'Update Work Type' : 'Add Work Type',
                style: GoogleFonts.aBeeZee(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _formCubit.submit(
      workTypeID: _editingWorkType?.workTypeID,
      workTypeName: _workTypeNameController.text,
      description: _descriptionController.text,
    );
  }

  void _onStateChange(BuildContext _, WorkTypeFormState state) {
    if (state.status == WorkTypeFormStatus.success) {
      final submittedWorkType = _buildSubmittedWorkType(state);
      _formCubit.clearFeedback(resetStatus: true);
      if (mounted) {
        Get.back(result: submittedWorkType);
      }
      return;
    }

    if (state.status == WorkTypeFormStatus.failure &&
        state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      _showFeedback(
        'Error',
        state.errorMessage!,
        isError: true,
        duration: const Duration(seconds: 4),
      );
      _formCubit.clearFeedback(resetStatus: true);
    }
  }

  WorkType _buildSubmittedWorkType(WorkTypeFormState state) {
    final now = DateTime.now().toIso8601String();
    final resolvedCode = _resolveGeneratedCode(state.generatedCode);
    final normalizedName = _workTypeNameController.text.trim();
    final normalizedDescription = _descriptionController.text.trim();

    if (_isEditMode && _editingWorkType != null) {
      return _editingWorkType!.copyWith(
        workTypeCode: resolvedCode,
        workTypeName: normalizedName,
        description: normalizedDescription,
        isActive: state.isActive,
        modifiedDate: now,
      );
    }

    return WorkType(
      workTypeID: -DateTime.now().microsecondsSinceEpoch,
      workTypeCode: resolvedCode,
      workTypeName: normalizedName,
      description: normalizedDescription,
      isActive: true,
      createdDate: now,
      modifiedDate: now,
    );
  }

  String _resolveGeneratedCode(String generatedCode) {
    final normalizedCode = generatedCode.trim();
    if (normalizedCode.isNotEmpty) {
      return normalizedCode;
    }

    if (_isEditMode && _editingWorkType != null) {
      return _editingWorkType!.workTypeCode;
    }

    return WorkTypeCodeGenerator.generate(_workTypeNameController.text.trim());
  }

  void _showFeedback(
    String title,
    String message, {
    required bool isError,
    Duration? duration,
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: isError ? Colors.red[400] : Colors.green[400],
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: duration,
      margin: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
    );
  }
}
