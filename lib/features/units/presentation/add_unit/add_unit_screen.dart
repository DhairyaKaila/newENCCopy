import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'add_unit_controller.dart';
import '../unit_master/unit_master_controller.dart';

class AddUnitScreen extends StatefulWidget {
  const AddUnitScreen({super.key});

  @override
  State<AddUnitScreen> createState() => _AddUnitScreenState();
}

class _AddUnitScreenState extends State<AddUnitScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _unitNameController = TextEditingController();
  final TextEditingController _symbolController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final AddUnitController controller = Get.put(AddUnitController());
  bool isEditMode = false;
  Unit? editingUnit;
  bool isActive = true;

  @override
  void initState() {
    super.initState();
    // Check if we're editing an existing unit
    if (Get.arguments != null) {
      editingUnit = Get.arguments as Unit;
      isEditMode = true;
      _unitNameController.text = editingUnit!.unitName;
      _symbolController.text = editingUnit!.unitSymbol;
      _remarksController.text = editingUnit!.description;
      isActive = editingUnit!.isActive;
    }
  }

  @override
  void dispose() {
    _unitNameController.dispose();
    _symbolController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          isEditMode ? 'Edit Unit' : 'Add Unit',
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
              // Unit Name
              _buildInputField('Unit Name', _unitNameController, Icons.straighten),
              const SizedBox(height: 12),
              
              // Symbol
              _buildInputField('Symbol', _symbolController, Icons.tag),
              const SizedBox(height: 12),
              
              // Remarks
              _buildInputField('Remarks', _remarksController, Icons.note, maxLines: 3, isOptional: true),
              const SizedBox(height: 16),
              
              // Active Status Toggle
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Active Status',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                    Switch(
                      value: isActive,
                      onChanged: (value) {
                        setState(() {
                          isActive = value;
                        });
                      },
                      activeColor: const Color(0xFFFFD700),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              
              // Submit Button
              _buildSubmitButton(),
            ],
          ),
        ),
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
              validator: isOptional ? null : (value) {
                if (value == null || value.isEmpty) {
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

  Widget _buildSubmitButton() {
    return Obx(
      () => Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFFFD700),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : () {
            if (_formKey.currentState!.validate()) {
              if (isEditMode && editingUnit != null) {
                controller.updateUnit(
                  unitID: editingUnit!.unitID,
                  unitName: _unitNameController.text.trim(),
                  unitSymbol: _symbolController.text.trim(),
                  description: _remarksController.text.trim(),
                  isActive: isActive,
                );
              } else {
                controller.addUnit(
                  unitName: _unitNameController.text.trim(),
                  unitSymbol: _symbolController.text.trim(),
                  description: _remarksController.text.trim(),
                  isActive: isActive,
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: controller.isLoading.value
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF14110E)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEditMode ? 'Updating...' : 'Adding...',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                  ],
                )
              : Text(
                  isEditMode ? 'Update Unit' : 'Add Unit',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF14110E),
                  ),
                ),
        ),
      ),
    );
  }
}
