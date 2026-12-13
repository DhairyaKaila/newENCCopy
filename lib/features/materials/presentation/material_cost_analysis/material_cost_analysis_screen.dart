import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MaterialCostAnalysisScreen extends StatefulWidget {
  const MaterialCostAnalysisScreen({super.key});

  @override
  State<MaterialCostAnalysisScreen> createState() => _MaterialCostAnalysisScreenState();
}

class _MaterialCostAnalysisScreenState extends State<MaterialCostAnalysisScreen> {
  DateTime? fromDate;
  DateTime? toDate;
  String? selectedSite;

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
                      'Material Cost Analysis',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14110E),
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
                  // Date Selection and Options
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
                          'Select Date Range & Options',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF14110E),
                          ),
                        ),
                        const SizedBox(height: 12),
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
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  fromDate = null;
                                  toDate = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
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
                                        fontSize: 12,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    child: _buildSummaryCard('Amount', '₹${_getTotalPurchase().round().toString()}', Colors.blue),
                  ),
                  const SizedBox(height: 20),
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

  // Calculation methods
  double _getTotalPurchase() {
    double total = 0;
    for (var material in _materialData) {
      total += (material['totalCost'] as num).toDouble();
    }
    return total;
  }

  double _getPaidAmount() {
    // Assuming 70% is paid
    return _getTotalPurchase() * 0.7;
  }

  double _getPendingAmount() {
    // Assuming 30% is pending
    return _getTotalPurchase() * 0.3;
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

  Widget _buildMaterialCard(Map<String, dynamic> material) {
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
                Icon(
                  _getMaterialIcon(material['name'] as String),
                  color: const Color(0xFFFFD700),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    material['name'] as String,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF14110E),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCostColor((material['totalCost'] as num).toDouble()),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '₹${(material['totalCost'] as num).toInt()}',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Total Quantity', '${material['totalQuantity']} ${material['unit']}'),
            _buildDetailRow('Average Rate', '₹${material['avgRate'].toStringAsFixed(2)}/${material['unit']}'),
            _buildDetailRow('Suppliers', '${material['supplierCount']} vendors'),
            _buildDetailRow('Last Supply', material['lastSupply'] as String),
            const SizedBox(height: 8),
            // Progress bar for cost visualization
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (material['totalCost'] as num).toDouble() / 100000, // Assuming max cost of 100k
                child: Container(
                  decoration: BoxDecoration(
                    color: _getCostColor((material['totalCost'] as num).toDouble()),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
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

  Color _getCostColor(double cost) {
    if (cost >= 80000) {
      return Colors.red;
    } else if (cost >= 50000) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  // Sample data for material cost analysis
  static const List<Map<String, dynamic>> _materialData = [
    {
      'name': 'Cement',
      'totalQuantity': 500,
      'unit': 'Bags',
      'avgRate': 350.0,
      'totalCost': 175000,
      'supplierCount': 3,
      'lastSupply': '2024-03-15',
    },
    {
      'name': 'Steel',
      'totalQuantity': 25,
      'unit': 'Ton',
      'avgRate': 4500.0,
      'totalCost': 112500,
      'supplierCount': 2,
      'lastSupply': '2024-03-14',
    },
    {
      'name': 'Sand',
      'totalQuantity': 80,
      'unit': 'Ton',
      'avgRate': 1200.0,
      'totalCost': 96000,
      'supplierCount': 4,
      'lastSupply': '2024-03-13',
    },
    {
      'name': 'Bricks',
      'totalQuantity': 15000,
      'unit': 'Pieces',
      'avgRate': 8.0,
      'totalCost': 120000,
      'supplierCount': 5,
      'lastSupply': '2024-03-12',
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
