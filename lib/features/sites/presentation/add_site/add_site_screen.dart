import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enc/app/constants/app_constants.dart';
import 'package:enc/features/home/domain/models/site_data.dart';

class AddSiteScreen extends StatefulWidget {
  const AddSiteScreen({super.key});

  @override
  State<AddSiteScreen> createState() => _AddSiteScreenState();
}

class _AddSiteScreenState extends State<AddSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _siteNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _remarksController = TextEditingController();
  bool _isActive = true;
  bool _isLoading = false;
  bool _isEditMode = false;
  int _siteId = 0;

  @override
  void initState() {
    super.initState();
    _checkEditMode();
  }

  @override
  void dispose() {
    _siteNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _checkEditMode() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null && arguments['isEdit'] == true) {
      final site = arguments['site'] as SiteData;
      setState(() {
        _isEditMode = true;
        _siteId = site.siteID;
        _siteNameController.text = site.name;
        _addressController.text = site.address;
        _cityController.text = site.city;
        _stateController.text = site.state;
        _pincodeController.text = site.pincode;
        _contactPersonController.text = site.contactPerson;
        _contactNumberController.text = site.contactNumber;
        _remarksController.text = site.remarks;
        _isActive = site.isActive;
      });
    }
  }

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.authTokenKey);
  }

  Future<void> _submitSite() async {
    final authToken = await _getAuthToken();

    final body = {
      'siteName': _siteNameController.text.trim(),
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'contactPerson': _contactPersonController.text.trim(),
      'contactNumber': _contactNumberController.text.trim(),
      'remarks': _remarksController.text.trim(),
      'isActive': _isActive,
    };

    final url = _isEditMode
        ? Uri.parse('${AppConstants.apiBaseUrl}/construction-sites/$_siteId')
        : Uri.parse('${AppConstants.apiBaseUrl}/construction-sites');

    try {
      final headers = {
        'Content-Type': 'application/json',
      };
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      final response = _isEditMode
          ? await http.put(url, headers: headers, body: jsonEncode(body))
          : await http.post(url, headers: headers, body: jsonEncode(body));

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'Success',
          _isEditMode ? 'Site updated successfully!' : 'Site added successfully!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withValues(alpha: 0.85),
          colorText: Colors.white,
          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
        );
        await Future.delayed(const Duration(milliseconds: 500));
        Get.offNamed('/home');
      } else {
        String errorMessage = 'Failed to ${_isEditMode ? "update" : "add"} site. Status: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['Message'] != null) {
            errorMessage = errorData['Message'];
          } else if (errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          // If parsing fails, use default message
        }
        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.withValues(alpha: 0.85),
          colorText: Colors.white,
          margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to ${_isEditMode ? "update" : "add"} site. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withValues(alpha: 0.85),
        colorText: Colors.white,
        margin: const EdgeInsets.only(top: 10, left: 16, right: 16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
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
          _isEditMode ? 'Edit Site' : 'Add Site',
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
              _buildInputField('Site Name', _siteNameController, Icons.business, isRequired: true),
              const SizedBox(height: 12),
              _buildInputField('Address', _addressController, Icons.location_on, maxLines: 3, isRequired: true),
              const SizedBox(height: 12),
              _buildInputField('City', _cityController, Icons.location_city, isRequired: true),
              const SizedBox(height: 12),
              _buildInputField('State', _stateController, Icons.map, isRequired: true),
              const SizedBox(height: 12),
              _buildInputField('Pincode', _pincodeController, Icons.pin, keyboardType: TextInputType.number, isRequired: true, validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter pincode';
                }
                if (value.trim().length != 6) {
                  return 'Pincode must be 6 digits';
                }
                return null;
              }),
              const SizedBox(height: 12),
              _buildInputField('Contact Person', _contactPersonController, Icons.person, isRequired: true),
              const SizedBox(height: 12),
              _buildInputField('Contact Number', _contactNumberController, Icons.phone, keyboardType: TextInputType.phone, isRequired: true, validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter contact number';
                }
                if (value.trim().length != 10) {
                  return 'Contact number must be 10 digits';
                }
                return null;
              }),
              const SizedBox(height: 12),
              _buildInputField('Remarks', _remarksController, Icons.note, maxLines: 3, isRequired: false),
              const SizedBox(height: 12),
              _buildActiveStatusSwitch(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratedCodeTile(String code, {bool isReadOnly = false}) {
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
              color: isReadOnly ? const Color(0xFFFFD700).withValues(alpha: 0.2) : const Color(0xFFFFD700).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.qr_code_2_outlined,
              color: isReadOnly ? const Color(0xFFFFD700) : const Color(0xFF14110E),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Site Code',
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

  Widget _buildInputField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, TextInputType? keyboardType, bool isRequired = false, bool readOnly = false, String? Function(String?)? validator}) {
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
              keyboardType: keyboardType,
              readOnly: readOnly,
              decoration: InputDecoration(
                hintText: readOnly ? 'Auto-generated' : 'Enter $label',
                hintStyle: GoogleFonts.aBeeZee(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF9E9E9E),
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: readOnly ? const Color(0xFFFFD700).withValues(alpha: 0.2) : const Color(0xFFEFEEEA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: readOnly ? const Color(0xFFFFD700) : const Color(0xFF757575)),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF14110E),
              ),
              validator: validator ?? (isRequired ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter $label';
                }
                return null;
              } : null),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStatusSwitch() {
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
                  _isActive ? 'Site is active' : 'Site is inactive',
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
            value: _isActive,
            onChanged: (value) {
              setState(() {
                _isActive = value;
              });
            },
            activeColor: const Color(0xFFFFD700),
            activeTrackColor: const Color(0xFFFFD700).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          foregroundColor: const Color(0xFF14110E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF14110E)),
                ),
              )
            : Text(
                _isEditMode ? 'Update' : 'Add Site',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await _submitSite();

    setState(() {
      _isLoading = false;
    });
  }
}
