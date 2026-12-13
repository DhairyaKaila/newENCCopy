import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class ViewAllReportsScreen extends StatelessWidget {
  const ViewAllReportsScreen({super.key});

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
                Text(
                  'View All Reports',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF14110E),
                  ),
                ),
                const SizedBox(height: 20),
                // Summary Cards
                _buildSummaryCard('Vendor wise Analysis', Icons.assignment, context),
                const SizedBox(height: 12),
                _buildSummaryCard('Material Cost Analysis', Icons.trending_up, context),
                const SizedBox(height: 12),
                _buildSummaryCard('Date Range Analysis', Icons.date_range, context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String value, IconData icon, BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (value == 'Material Cost Analysis') {
          Get.toNamed('/material-cost-analysis');
        } else if (value == 'Vendor wise Analysis') {
          Get.toNamed('/vendor-wise-analysis');
        } else if (value == 'Date Range Analysis') {
          Get.toNamed('/date-range-analysis');
        }
      },
      child: SizedBox(
        width: double.infinity,
        child: Container(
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
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFFFD700), size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.aBeeZee(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                    if (value == 'Material Cost Analysis' || value == 'Vendor wise Analysis' || value == 'Date Range Analysis')
                      Text(
                        'Tap to view details',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
              if (value == 'Material Cost Analysis' || value == 'Vendor wise Analysis' || value == 'Date Range Analysis')
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

}
