import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SentRequestScreen extends StatefulWidget {
  const SentRequestScreen({super.key});

  @override
  State<SentRequestScreen> createState() => _SentRequestScreenState();
}

class _SentRequestScreenState extends State<SentRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _vehicleNoController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String? _fromSite;
  String? _toSite;
  String? _material;
  String? _unit;

  final List<String> _sites = [
    'Construction Site A',
    'Residential Complex B',
    'Commercial Center C',
  ];

  final List<String> _materials = [
    'Cement',
    'Sand',
    'Steel Bars',
    'Bricks',
  ];

  final List<String> _units = [
    'Bags',
    'Kg',
    'Ton',
    'Liters',
    'Pieces',
  ];

  @override
  void initState() {
    super.initState();
    _dateController.text = DateTime.now().toString().split(' ')[0];
  }

  @override
  void dispose() {
    _dateController.dispose();
    _quantityController.dispose();
    _vehicleNoController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF5CD), Color(0xFFFFF5CD), Color(0xFFFEFBED)],
            stops: [0.0, 0.2, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back, color: Color(0xFF14110E)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Sent Request',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        _buildDateField('Material transfer Date', _dateController),
                        const SizedBox(height: 16),
                        _buildDropdownField('FromSite', _fromSite, _sites, (value) {
                          setState(() {
                            _fromSite = value;
                          });
                        }),
                        const SizedBox(height: 16),
                        _buildDropdownField('ToSite', _toSite, _sites, (value) {
                          setState(() {
                            _toSite = value;
                          });
                        }),
                        const SizedBox(height: 16),
                        _buildDropdownField('Material', _material, _materials, (value) {
                          setState(() {
                            _material = value;
                          });
                        }),
                        const SizedBox(height: 16),
                        _buildTextField('Quantity', _quantityController, keyboardType: TextInputType.number),
                        const SizedBox(height: 16),
                        _buildDropdownField('Unit', _unit, _units, (value) {
                          setState(() {
                            _unit = value;
                          });
                        }),
                        const SizedBox(height: 16),
                        _buildTextField('VehicleNo', _vehicleNoController),
                        const SizedBox(height: 16),
                        _buildTextField('Remarks', _remarksController, maxLines: 3),
                        const SizedBox(height: 24),
                        _buildSendButton(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.aBeeZee(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter $label';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.aBeeZee(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                ),
              )
              .toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.aBeeZee(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
            suffixIcon: IconButton(
              onPressed: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (pickedDate != null) {
                  setState(() {
                    controller.text = pickedDate.toString().split(' ')[0];
                  });
                }
              },
              icon: const Icon(Icons.calendar_today),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            if (_fromSite == _toSite) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('FromSite and ToSite cannot be the same')),
              );
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Request sent successfully!'),
                backgroundColor: Color(0xFFFFD700),
              ),
            );
            Navigator.pop(context);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFD700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Sent Request',
          style: GoogleFonts.aBeeZee(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF14110E),
          ),
        ),
      ),
    );
  }
}
