import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class ApproveTransferScreen extends StatefulWidget {
  const ApproveTransferScreen({super.key});

  @override
  State<ApproveTransferScreen> createState() => _ApproveTransferScreenState();
}

class _ApproveTransferScreenState extends State<ApproveTransferScreen> {
  int _selectedTabIndex = 0;

  final List<Map<String, String>> _transfers = const [
    {
      'materialTransferDate': '2024-03-15',
      'fromSite': 'Construction Site A',
      'toSite': 'Residential Complex B',
      'materialName': 'Cement',
      'quantity': '100',
      'unit': 'Bags',
      'vehicleNo': 'GJ01AB1234',
      'remarks': 'Urgent requirement',
      'status': 'Pending',
    },
    {
      'materialTransferDate': '2024-03-13',
      'fromSite': 'Residential Complex B',
      'toSite': 'Commercial Center C',
      'materialName': 'Steel Bars',
      'quantity': '2',
      'unit': 'Ton',
      'vehicleNo': 'GJ02CD5678',
      'remarks': 'Handle with care',
      'status': 'Pending',
    },
    {
      'materialTransferDate': '2024-03-11',
      'fromSite': 'Construction Site A',
      'toSite': 'Commercial Center C',
      'materialName': 'Sand',
      'quantity': '5',
      'unit': 'Ton',
      'vehicleNo': 'GJ05MN7788',
      'remarks': 'Approved transfer',
      'status': 'Approved',
    },
    {
      'materialTransferDate': '2024-03-09',
      'fromSite': 'Commercial Center C',
      'toSite': 'Construction Site A',
      'materialName': 'Bricks',
      'quantity': '1000',
      'unit': 'Pieces',
      'vehicleNo': 'GJ03EF1122',
      'remarks': 'Rejected due to stock mismatch',
      'status': 'Rejected',
    },
    {
      'materialTransferDate': '2024-03-07',
      'fromSite': 'Residential Complex B',
      'toSite': 'Construction Site A',
      'materialName': 'Cement',
      'quantity': '50',
      'unit': 'Bags',
      'vehicleNo': 'GJ07PQ8899',
      'remarks': 'Pending approval',
      'status': 'Pending',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final selectedStatus = _selectedTabIndex == 0 ? 'Pending' : 'Approved';
    final filteredTransfers = _transfers.where((t) => t['status'] == selectedStatus).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/sent-request');
        },
        backgroundColor: const Color(0xFFFFD700),
        child: const Icon(Icons.add, color: Color(0xFF14110E)),
      ),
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
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      Text(
                        'Approve Transfers',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.6)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedTabIndex = 0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _selectedTabIndex == 0 ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Pending',
                                      style: GoogleFonts.aBeeZee(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF14110E),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedTabIndex = 1),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _selectedTabIndex == 1 ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Approved',
                                      style: GoogleFonts.aBeeZee(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF14110E),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final transfer = filteredTransfers[index];
                      return _buildTransferCard(transfer);
                    },
                    childCount: filteredTransfers.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransferCard(Map<String, String> transfer) {
    final status = transfer['status'] ?? '';
    Color statusColor;
    Color statusBgColor;
    
    switch (status) {
      case 'Approved':
        statusColor = Colors.green;
        statusBgColor = Colors.green.withOpacity(0.2);
        break;
      case 'Rejected':
        statusColor = Colors.red;
        statusBgColor = Colors.red.withOpacity(0.2);
        break;
      default:
        statusColor = Colors.orange;
        statusBgColor = Colors.orange.withOpacity(0.2);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Material Transfer',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF14110E),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Material transfer Date', transfer['materialTransferDate'] ?? ''),
            _buildDetailRow('FromSite', transfer['fromSite'] ?? ''),
            _buildDetailRow('ToSite', transfer['toSite'] ?? ''),
            _buildDetailRow('Material name', transfer['materialName'] ?? ''),
            _buildDetailRow('Quantity', transfer['quantity'] ?? ''),
            _buildDetailRow('Unit', transfer['unit'] ?? ''),
            _buildDetailRow('VehicleNo', transfer['vehicleNo'] ?? ''),
            _buildDetailRow('Remarks', transfer['remarks'] ?? ''),
            if (status == 'Pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        // TODO: Reject transfer
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.1),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Approve transfer
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: const Color(0xFF14110E),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              '$label:',
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF14110E),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
