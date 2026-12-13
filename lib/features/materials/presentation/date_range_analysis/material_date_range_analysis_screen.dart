import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MaterialDateRangeAnalysisScreen extends StatefulWidget {
  const MaterialDateRangeAnalysisScreen({super.key});

  @override
  State<MaterialDateRangeAnalysisScreen> createState() => _MaterialDateRangeAnalysisScreenState();
}

class _MaterialDateRangeAnalysisScreenState extends State<MaterialDateRangeAnalysisScreen> {
  String _selectedRange = 'Last 30 Days';
  String? selectedSite;
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _dateRanges = [
    'Last 7 Days',
    'Last 30 Days',
    'Last 3 Months',
    'Last 6 Months',
    'Custom Range'
  ];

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
                        'Material Date Range Analysis',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14110E),
                        ),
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
                if (selectedSite != null) ...[
                  // Date Range Selector
                  _buildDateRangeSelector(),
                  const SizedBox(height: 20),
                  // Material Cards
                  ..._getAllMaterials().map((material) => _buildMaterialCard(material)).toList(),
                ] else ...[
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_city,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Please select a site to view analysis',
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
    ));
  }

  Widget _buildDateRangeSelector() {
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
          // Header Row with Title and Reset Button
          Row(
            children: [
              Text(
                'Select Date Range',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF14110E),
                ),
              ),
              const Spacer(),
              // Reset Button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                    _selectedRange = 'Last 30 Days';
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh,
                        size: 14,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Reset',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
                            _startDate != null 
                              ? _formatDate(_startDate!)
                              : 'From Date',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              color: _startDate != null ? const Color(0xFF14110E) : Colors.grey[600],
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
                            _endDate != null 
                              ? _formatDate(_endDate!)
                              : 'To Date',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              color: _endDate != null ? const Color(0xFF14110E) : Colors.grey[600],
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
          if (_startDate != null && _endDate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.date_range, color: Colors.grey[600], size: 16),
                const SizedBox(width: 4),
                Text(
                  '${_formatDate(_startDate!)} - ${_formatDate(_endDate!)}',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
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


  Widget _buildAnalysisContent() {
    return ListView.builder(
      itemCount: _dailyData.length,
      itemBuilder: (context, index) {
        final data = _dailyData[index];
        return _buildDateAnalysisCard(data);
      },
    );
  }

  List<Map<String, dynamic>> _getAllMaterials() {
    final List<Map<String, dynamic>> allMaterials = [];
    for (final day in _dailyData) {
      final materials = day['materials'] as List<Map<String, dynamic>>;
      for (final material in materials) {
        allMaterials.add({
          ...material,
          'date': day['date'],
          'dayName': day['dayName'],
        });
      }
    }
    return allMaterials;
  }

  Widget _buildMaterialCard(Map<String, dynamic> material) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Material Header - Name and Date
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getMaterialIcon(material['name'] as String),
                    color: const Color(0xFFFFD700),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        material['name'] as String,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      Text(
                        '${material['date']} (${material['dayName']})',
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
            const SizedBox(height: 16),
            
            // Material Details - One per line
            _buildDetailLine('Quantity & Unit', '${material['quantity']} ${material['unit']}', Icons.inventory_2, Colors.blue),
            _buildDetailLine('Rate per Unit', '₹${material['rate'] ?? (material['amount'] ~/ material['quantity'])}', Icons.currency_rupee, Colors.green),
            _buildDetailLine('Total Amount', '₹${material['amount']}', Icons.calculate, Colors.orange),
            _buildDetailLine('Vehicle Number', material['vehicleNo'] ?? 'GJ-06-AB-1234', Icons.directions_car, Colors.purple),
            _buildDetailLine('Challan Photo', '', Icons.photo_camera, Colors.red, onViewChallan: () => _showChallanPhoto(material['challanNo'] ?? 'CH-001')),
            _buildDetailLine('Received By', material['photoReceivedBy'] ?? 'John Doe', Icons.person, Colors.teal),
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
                    material['remarks'] ?? 'All materials delivered on time with good quality',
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
                    'Created: ${material['createdAt'] ?? '${material['date']} 10:30 AM'}',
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

  Widget _buildDateAnalysisCard(Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_today,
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
                        data['date'] as String,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      Text(
                        data['dayName'] as String,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getVolumeColor(data['totalVolume'] as int),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${data['totalVolume']} items',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Materials breakdown
            ...(data['materials'] as List<Map<String, dynamic>>).map((material) {
              return _buildMaterialBreakdown(material);
            }).toList(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDetailRow('Total Value', '₹${data['totalValue'].toString()}'),
                ),
                Expanded(
                  child: _buildDetailRow('Vendors', '${data['vendorCount']}'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Progress bar for volume visualization
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (data['totalVolume'] as int) / 100, // Assuming max volume of 100
                child: Container(
                  decoration: BoxDecoration(
                    color: _getVolumeColor(data['totalVolume'] as int),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialBreakdown(Map<String, dynamic> material) {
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
              '${material['name']}: ${material['quantity']} ${material['unit']}',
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label:',
          style: GoogleFonts.aBeeZee(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: GoogleFonts.aBeeZee(
            fontSize: 12,
            color: Colors.grey[700],
          ),
        ),
      ],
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

  Color _getVolumeColor(int volume) {
    if (volume >= 80) {
      return Colors.red;
    } else if (volume >= 50) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  double _getTotalCost() {
    double total = 0;
    for (final day in _dailyData) {
      total += (day['totalValue'] as num).toDouble();
    }
    return total;
  }

  double _getPaidAmount() {
    return _getTotalCost() * 0.7;
  }

  double _getPendingAmount() {
    return _getTotalCost() * 0.3;
  }

  // Date picker methods
  Future<void> _selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        _selectedRange = 'Custom Range';
      });
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
        _selectedRange = 'Custom Range';
      });
    }
  }

  void _updateDateRange(String range) {
    final now = DateTime.now();
    switch (range) {
      case 'Last 7 Days':
        _startDate = now.subtract(const Duration(days: 7));
        _endDate = now;
        break;
      case 'Last 30 Days':
        _startDate = now.subtract(const Duration(days: 30));
        _endDate = now;
        break;
      case 'Last 3 Months':
        _startDate = DateTime(now.year, now.month - 3, now.day);
        _endDate = now;
        break;
      case 'Last 6 Months':
        _startDate = DateTime(now.year, now.month - 6, now.day);
        _endDate = now;
        break;
    }
    setState(() {});
  }

  void _showCustomDateRangePicker() {
    // For demo purposes, set a custom range
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month - 2, now.day - 15);
    _endDate = DateTime(now.year, now.month - 1, now.day + 10);
    setState(() {});
  }

  // Sample data for daily analysis
  static const List<Map<String, dynamic>> _dailyData = [
    {
      'date': '15/03/2024',
      'dayName': 'Friday',
      'totalVolume': 85,
      'totalValue': 125000,
      'vendorCount': 3,
      'materials': [
        {'name': 'Cement', 'quantity': 150, 'unit': 'Bags', 'amount': 52500},
        {'name': 'Sand', 'quantity': 25, 'unit': 'Ton', 'amount': 30000},
        {'name': 'Steel', 'quantity': 8, 'unit': 'Ton', 'amount': 36000},
      ],
    },
    {
      'date': '14/03/2024',
      'dayName': 'Thursday',
      'totalVolume': 62,
      'totalValue': 98000,
      'vendorCount': 2,
      'materials': [
        {'name': 'Bricks', 'quantity': 4000, 'unit': 'Pieces', 'amount': 32000},
        {'name': 'Cement', 'quantity': 100, 'unit': 'Bags', 'amount': 35000},
        {'name': 'Sand', 'quantity': 12, 'unit': 'Ton', 'amount': 14400},
      ],
    },
    {
      'date': '13/03/2024',
      'dayName': 'Wednesday',
      'totalVolume': 45,
      'totalValue': 76000,
      'vendorCount': 4,
      'materials': [
        {'name': 'Steel', 'quantity': 6, 'unit': 'Ton', 'amount': 27000},
        {'name': 'Cement', 'quantity': 80, 'unit': 'Bags', 'amount': 28000},
        {'name': 'Bricks', 'quantity': 1375, 'unit': 'Pieces', 'amount': 11000},
      ],
    },
    {
      'date': '12/03/2024',
      'dayName': 'Tuesday',
      'totalVolume': 73,
      'totalValue': 112000,
      'vendorCount': 3,
      'materials': [
        {'name': 'Sand', 'quantity': 20, 'unit': 'Ton', 'amount': 24000},
        {'name': 'Cement', 'quantity': 120, 'unit': 'Bags', 'amount': 42000},
        {'name': 'Steel', 'quantity': 10, 'unit': 'Ton', 'amount': 45000},
      ],
    },
    {
      'date': '11/03/2024',
      'dayName': 'Monday',
      'totalVolume': 38,
      'totalValue': 65000,
      'vendorCount': 2,
      'materials': [
        {'name': 'Bricks', 'quantity': 3750, 'unit': 'Pieces', 'amount': 30000},
        {'name': 'Sand', 'quantity': 15, 'unit': 'Ton', 'amount': 18000},
        {'name': 'Cement', 'quantity': 60, 'unit': 'Bags', 'amount': 21000},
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
