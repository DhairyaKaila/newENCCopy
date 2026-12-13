import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VendorWiseMaterialAnalysisScreen extends StatefulWidget {
  const VendorWiseMaterialAnalysisScreen({super.key});

  @override
  State<VendorWiseMaterialAnalysisScreen> createState() => _VendorWiseMaterialAnalysisScreenState();
}

class _VendorWiseMaterialAnalysisScreenState extends State<VendorWiseMaterialAnalysisScreen> {
  String? selectedVendor;
  String? selectedSite;
  DateTime? fromDate;
  DateTime? toDate;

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
          child: SingleChildScrollView(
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
                    Expanded(
                      child: Text(
                        'Vendor wise Material Analysis',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14110E),
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Site Selection
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Site',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Site Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedSite,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF14110E)),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        hint: Text(
                          'Choose a site',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        items: _siteData.map((site) {
                          return DropdownMenuItem<String>(
                            value: site['name'] as String,
                            child: Text(
                              site['name'] as String,
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                color: const Color(0xFF14110E),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            selectedSite = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Vendor and Date Selection
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Vendor & Date Range',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Vendor Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedVendor,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF14110E)),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        hint: Text(
                          'Choose a vendor',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        items: _vendorData.map((vendor) {
                          return DropdownMenuItem<String>(
                            value: vendor['name'] as String,
                            child: Text(
                              vendor['name'] as String,
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                color: const Color(0xFF14110E),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            selectedVendor = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      // Date Selection Row
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectFromDate(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        fromDate != null 
                                          ? '${fromDate!.day}/${fromDate!.month}/${fromDate!.year}'
                                          : 'From Date',
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 14,
                                          color: fromDate != null ? const Color(0xFF14110E) : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectToDate(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        toDate != null 
                                          ? '${toDate!.day}/${toDate!.month}/${toDate!.year}'
                                          : 'To Date',
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 14,
                                          color: toDate != null ? const Color(0xFF14110E) : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Show vendor data only when vendor is selected
                if (selectedVendor != null) ...[
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard('Amount', 
                          '₹${_getSelectedVendorData()!['totalValue'].toString()}', Colors.blue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Selected Vendor Card
                  _buildVendorCard(_getSelectedVendorData()!),
                  const SizedBox(height: 20),
                  // Material Cards
                  ..._getSelectedVendorMaterials().map((material) => 
                    _buildMaterialCard(material, _getSelectedVendorData()!)
                  ).toList(),
                ] else ...[
                  // Show message when no vendor is selected
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.business,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Please select a vendor to view analysis',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  // Date picker methods
  Future<void> _selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != fromDate) {
      setState(() {
        fromDate = picked;
      });
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? DateTime.now(),
      firstDate: fromDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != toDate) {
      setState(() {
        toDate = picked;
      });
    }
  }

  // Helper method to get selected vendor data
  Map<String, dynamic>? _getSelectedVendorData() {
    if (selectedVendor == null) return null;
    return _vendorData.firstWhere(
      (vendor) => vendor['name'] == selectedVendor,
      orElse: () => _vendorData.first,
    );
  }

  // Helper method to get selected vendor materials
  List<Map<String, dynamic>> _getSelectedVendorMaterials() {
    final vendorData = _getSelectedVendorData();
    if (vendorData == null) return [];
    return List<Map<String, dynamic>>.from(vendorData['materials'] as List);
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.aBeeZee(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorCard(Map<String, dynamic> vendor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vendor Header - Only Name and Contact
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.business,
                    color: Color(0xFFFFD700),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vendor['name'] as String,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      Text(
                        vendor['mobile'] as String,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialCard(Map<String, dynamic> material, Map<String, dynamic> vendor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Material Header - Only Name
            Text(
              material['name'] as String,
              style: GoogleFonts.aBeeZee(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF14110E),
              ),
            ),
            const SizedBox(height: 16),
            
            // Material Details - One per line
            _buildDetailLine('Quantity & Unit', '${material['quantity']} ${material['unit']}', Icons.inventory_2, Colors.blue),
            _buildDetailLine('Rate per Unit', '₹${material['rate']}', Icons.currency_rupee, Colors.green),
            _buildDetailLine('Amount', '₹${material['amount']}', Icons.calculate, Colors.orange),
            _buildDetailLine('Vehicle Number', vendor['vehicleNo'] as String, Icons.directions_car, Colors.purple),
            _buildDetailLine('Challan Photo', '', Icons.photo_camera, Colors.red, onViewChallan: () => _showChallanPhoto(vendor['challanNo'] as String)),
            _buildDetailLine('Received By', vendor['photoReceivedBy'] as String, Icons.person, Colors.teal),
            const SizedBox(height: 12),
            
            // Remarks
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.comment,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Remarks',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vendor['remarks'] as String,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 13,
                      color: const Color(0xFF14110E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Created At Timestamp
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF14110E).withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Created: ${vendor['createdAt']}',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailLine(String label, String value, IconData icon, Color color, {VoidCallback? onViewChallan}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          if (onViewChallan != null) ...[
            GestureDetector(
              onTap: onViewChallan,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  'View',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: Text(
                value,
                style: GoogleFonts.aBeeZee(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF14110E),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showChallanPhoto(String challanNo) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Challan Photo',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Challan photo would be displayed here',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Close',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMaterialRow(Map<String, dynamic> material) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            _getMaterialIcon(material['name'] as String),
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${material['name']} - ${material['quantity']} ${material['unit']}',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ),
          Text(
            '₹${material['amount'].toString()}',
            style: GoogleFonts.aBeeZee(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF14110E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 13,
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

  Widget _buildMaterialDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF14110E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMaterialIcon(String materialName) {
    switch (materialName.toLowerCase()) {
      case 'cement':
        return Icons.construction;
      case 'sand':
        return Icons.beach_access;
      case 'steel':
        return Icons.build;
      case 'bricks':
        return Icons.grid_view;
      default:
        return Icons.category;
    }
  }

  Color _getVendorPerformanceColor(String performance) {
    switch (performance) {
      case 'Excellent':
        return Colors.green;
      case 'Good':
        return Colors.blue;
      case 'Average':
        return Colors.orange;
      case 'Poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  double _getPerformanceFactor(String performance) {
    switch (performance) {
      case 'Excellent':
        return 1.0;
      case 'Good':
        return 0.75;
      case 'Average':
        return 0.5;
      case 'Poor':
        return 0.25;
      default:
        return 0.5;
    }
  }

  // Sample data for vendor-wise material analysis
  static const List<Map<String, dynamic>> _vendorData = [
    {
      'name': 'Vendor 1',
      'mobile': '9876543210',
      'performance': 'Excellent',
      'totalValue': 85000,
      'lastSupply': '2024-03-15',
      'vehicleNo': 'GJ-06-AB-1234',
      'challanNo': 'CH-2024-001',
      'photoReceivedBy': 'John Doe',
      'remarks': 'All materials delivered on time with good quality',
      'createdAt': '2024-03-15 10:30 AM',
      'materials': [
        {'name': 'Cement', 'quantity': 150, 'unit': 'Bags', 'rate': 350, 'amount': 52500},
        {'name': 'Steel', 'quantity': 8, 'unit': 'Ton', 'rate': 4500, 'amount': 36000},
      ],
    },
    {
      'name': 'Vendor 2',
      'mobile': '9876543211',
      'performance': 'Good',
      'totalValue': 62000,
      'lastSupply': '2024-03-14',
      'vehicleNo': 'GJ-05-XY-5678',
      'challanNo': 'CH-2024-002',
      'photoReceivedBy': 'Jane Smith',
      'remarks': 'Delivery delayed by 1 day but quality is good',
      'createdAt': '2024-03-14 02:45 PM',
      'materials': [
        {'name': 'Sand', 'quantity': 25, 'unit': 'Ton', 'rate': 1200, 'amount': 30000},
        {'name': 'Bricks', 'quantity': 4000, 'unit': 'Pieces', 'rate': 8, 'amount': 32000},
      ],
    },
    {
      'name': 'Vendor 3',
      'mobile': '9876543212',
      'performance': 'Good',
      'totalValue': 45000,
      'lastSupply': '2024-03-13',
      'vehicleNo': 'GJ-11-MN-9012',
      'challanNo': 'CH-2024-003',
      'photoReceivedBy': 'Mike Johnson',
      'remarks': 'Standard delivery as per schedule',
      'createdAt': '2024-03-13 11:20 AM',
      'materials': [
        {'name': 'Cement', 'quantity': 100, 'unit': 'Bags', 'rate': 350, 'amount': 35000},
        {'name': 'Sand', 'quantity': 12, 'unit': 'Ton', 'rate': 1200, 'amount': 14400},
      ],
    },
    {
      'name': 'Vendor 4',
      'mobile': '9876543213',
      'performance': 'Average',
      'totalValue': 38000,
      'lastSupply': '2024-03-12',
      'vehicleNo': 'GJ-09-PQ-3456',
      'challanNo': 'CH-2024-004',
      'photoReceivedBy': 'Sarah Wilson',
      'remarks': 'Some materials were of lower quality',
      'createdAt': '2024-03-12 04:15 PM',
      'materials': [
        {'name': 'Steel', 'quantity': 6, 'unit': 'Ton', 'rate': 4500, 'amount': 27000},
        {'name': 'Bricks', 'quantity': 1375, 'unit': 'Pieces', 'rate': 8, 'amount': 11000},
      ],
    },
    {
      'name': 'Vendor 5',
      'mobile': '9876543214',
      'performance': 'Excellent',
      'totalValue': 55000,
      'lastSupply': '2024-03-11',
      'vehicleNo': 'GJ-08-RS-7890',
      'challanNo': 'CH-2024-005',
      'photoReceivedBy': 'Tom Brown',
      'remarks': 'Excellent service and quality materials',
      'createdAt': '2024-03-11 09:00 AM',
      'materials': [
        {'name': 'Cement', 'quantity': 80, 'unit': 'Bags', 'rate': 350, 'amount': 28000},
        {'name': 'Sand', 'quantity': 20, 'unit': 'Ton', 'rate': 1200, 'amount': 24000},
        {'name': 'Bricks', 'quantity': 375, 'unit': 'Pieces', 'rate': 8, 'amount': 3000},
      ],
    },
  ];

  // Sample data for sites
  static const List<Map<String, dynamic>> _siteData = [
    {'name': 'Site A'},
    {'name': 'Site B'},
    {'name': 'Site C'},
    {'name': 'Site D'},
    {'name': 'Site E'},
  ];
}
