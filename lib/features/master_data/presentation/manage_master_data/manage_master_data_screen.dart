import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class ManageMasterDataScreen extends StatelessWidget {
  const ManageMasterDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFECE8E7),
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
                        'Manage Master Data',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF14110E),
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
                      final masterDataItems = [
                        {'title': 'Material Master', 'subtitle': 'Manage construction materials', 'icon': Icons.category, 'route': '/material-master'},
                        {'title': 'Vendor Master', 'subtitle': 'Manage vendor information', 'icon': Icons.people, 'route': '/vendor-master'},
                        {'title': 'Unit Master', 'subtitle': 'Manage measurement units', 'icon': Icons.straighten, 'route': '/unit-master'},
                      ];

                      final item = masterDataItems[index];
                      return _buildMasterDataCard(
                        context,
                        item['title'] as String,
                        item['subtitle'] as String,
                        item['icon'] as IconData,
                        item['route'] as String?,
                      );
                    },
                    childCount: 3,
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

  Widget _buildMasterDataCard(BuildContext context, String title, String subtitle, IconData icon, [String? route]) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFFF8F4F3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (route != null) {
            Get.toNamed(route);
          }
        },
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFECE8E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF757575), size: 24),
          ),
          title: Text(
            title,
            style: GoogleFonts.aBeeZee(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF14110E),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF14110E)),
        ),
      ),
    );
  }
}
