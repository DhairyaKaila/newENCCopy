import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:excel/excel.dart' as excel;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../../../home/domain/models/site_data.dart';
import '../../data/repositories/material_receipt_repository_impl.dart';
import '../../data/datasources/material_receipt_remote_data_source.dart';
import '../../data/models/material_receipt_detail_model.dart';
import '../material_receipt_detail_provider.dart';
import '../../../../app/constants/app_constants.dart';

class MaterialReceiptAnalysisDetailScreen extends StatefulWidget {
  final SiteData site;
  final int? vendorID;
  final String? vendorName;
  final int? materialID;
  final String? materialName;
  final DateTime? startDate;
  final DateTime? endDate;

  const MaterialReceiptAnalysisDetailScreen({
    super.key,
    required this.site,
    this.vendorID,
    this.vendorName,
    this.materialID,
    this.materialName,
    this.startDate,
    this.endDate,
  });

  @override
  State<MaterialReceiptAnalysisDetailScreen> createState() => _MaterialReceiptAnalysisDetailScreenState();
}

class _MaterialReceiptAnalysisDetailScreenState extends State<MaterialReceiptAnalysisDetailScreen> {
  late MaterialReceiptDetailProvider _provider;

  @override
  void initState() {
    super.initState();
    _initializeProvider();
  }

  void _initializeProvider() {
    final remoteDataSource = MaterialReceiptRemoteDataSourceImpl(client: http.Client());
    final repository = MaterialReceiptRepositoryImpl(remoteDataSource: remoteDataSource);
    _provider = MaterialReceiptDetailProvider(repository: repository);
    
    _provider.loadAnalysisData(
      vendorID: widget.vendorID,
      siteId: widget.site.siteID,
      materialID: widget.materialID,
      startDate: widget.startDate,
      endDate: widget.endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFEFEEEA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF1F2937), size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Analysis Details',
            style: GoogleFonts.aBeeZee(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: true,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          ),
        ),
        body: Consumer<MaterialReceiptDetailProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilterSummarySkeleton(),
                    const SizedBox(height: 20),
                    _buildSkeletonLoader(),
                    const SizedBox(height: 20),
                    _buildSkeletonLoader(),
                    const SizedBox(height: 20),
                    _buildSkeletonLoader(),
                  ],
                ),
              );
            }

            if (provider.errorMessage != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage!,
                      style: GoogleFonts.aBeeZee(fontSize: 16, color: Colors.grey[700]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        provider.loadAnalysisData(
                          vendorID: widget.vendorID,
                          siteId: widget.site.siteID,
                          materialID: widget.materialID,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (provider.receipts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      'No data found',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSummary(provider),
                  const SizedBox(height: 20),
                  ...provider.receipts.map<Widget>((receipt) => _buildReceiptCard(receipt)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterSummary(MaterialReceiptDetailProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters Applied',
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _exportToExcel(provider, openOnly: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.download,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Download',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _exportToExcel(provider, shareOnly: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.share,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Share',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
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
          const SizedBox(height: 12),
          _buildFilterRow('Site', widget.site.name),
          if (widget.vendorName != null) _buildFilterRow('Vendor', widget.vendorName!),
          if (widget.materialName != null) _buildFilterRow('Material', widget.materialName!),
          if (widget.startDate != null) _buildFilterRow('Start Date', _formatDate(widget.startDate!)),
          if (widget.endDate != null) _buildFilterRow('End Date', _formatDate(widget.endDate!)),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(MaterialReceiptDetailProvider provider) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _exportToExcel(provider),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.download,
                  size: 18,
                  color: const Color(0xFF3B82F6),
                ),
                const SizedBox(width: 6),
                Text(
                  'Download',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF3B82F6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(MaterialReceiptDetailModel receipt) {
    final unitDisplay = receipt.unitName != null && receipt.unitName!.isNotEmpty 
        ? ' (${receipt.unitName})' 
        : '';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Total Amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '₹${receipt.amount.toStringAsFixed(2)}',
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
            // Material Name + Vendor Name
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${receipt.materialName ?? 'Unknown Material'}$unitDisplay',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        receipt.vendorName ?? 'Unknown Vendor',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Three Column Details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildCompactDetail('Qty', '${receipt.quantity.toStringAsFixed(2)}'),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: _buildCompactDetail('Rate', '₹${receipt.rate.toStringAsFixed(2)}'),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: _buildCompactDetail('GST', '${receipt.gst.toStringAsFixed(0)}%'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Bottom Info Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.directions_car, size: 14, color: Colors.grey[700]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    receipt.vehicleNumber,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.receipt_long, size: 14, color: Colors.grey[700]),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    receipt.receiptNumber,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            // Remarks
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Text(
                (receipt.remarks ?? '').isEmpty ? 'No remarks' : (receipt.remarks ?? ''),
                style: GoogleFonts.aBeeZee(
                  fontSize: 12,
                  color: Colors.grey[800],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Footer Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      _formatDateTime(receipt.createdDate.toIso8601String()),
                      style: GoogleFonts.aBeeZee(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                _buildChallanButton(context, receipt.challanPhoto),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactDetail(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.aBeeZee(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.aBeeZee(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    } catch (e) {
      return dateTime;
    }
  }

  Widget _buildSkeletonLoader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5E5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Total Amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSkeletonBox(height: 28, width: 80),
              ],
            ),
            const SizedBox(height: 12),
            // Material Name + Vendor Name
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSkeletonBox(height: 20, width: double.infinity),
                      const SizedBox(height: 8),
                      _buildSkeletonBox(height: 14, width: 150),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Three Column Details
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildSkeletonBox(height: 32, width: double.infinity)),
                  Container(width: 1, height: 28, color: const Color(0xFFE5E5E5)),
                  Expanded(child: _buildSkeletonBox(height: 32, width: double.infinity)),
                  Container(width: 1, height: 28, color: const Color(0xFFE5E5E5)),
                  Expanded(child: _buildSkeletonBox(height: 32, width: double.infinity)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Bottom Info Row
            Row(
              children: [
                _buildSkeletonBox(height: 26, width: 26, isCircle: true),
                const SizedBox(width: 8),
                Expanded(child: _buildSkeletonBox(height: 12, width: 100)),
                const SizedBox(width: 16),
                _buildSkeletonBox(height: 26, width: 26, isCircle: true),
                const SizedBox(width: 8),
                Expanded(child: _buildSkeletonBox(height: 12, width: 100)),
              ],
            ),
            // Remarks
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 40,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: _buildSkeletonBox(height: 12, width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSummarySkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonBox(height: 14, width: 100),
          const SizedBox(height: 12),
          _buildSkeletonBox(height: 12, width: 200),
          const SizedBox(height: 8),
          _buildSkeletonBox(height: 12, width: 150),
          const SizedBox(height: 8),
          _buildSkeletonBox(height: 12, width: 180),
        ],
      ),
    );
  }

  Widget _buildSkeletonBox({required double height, required double width, bool isCircle = false}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: isCircle ? null : BorderRadius.circular(4),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: _buildShimmerEffect(),
    );
  }

  Widget _buildShimmerEffect() {
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [
            Colors.grey[300]!,
            Colors.grey[200]!,
            Colors.grey[300]!,
          ],
          stops: const [0.0, 0.5, 1.0],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(bounds);
      },
      child: const ColoredBox(color: Colors.white),
    );
  }

  Widget _buildChallanButton(BuildContext context, String? challanPath) {
    // Check if challanPath is null, empty, or "Not Available"
    if (challanPath == null || challanPath.isEmpty || challanPath == 'Not Available') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.photo_camera_outlined,
              size: 16,
              color: Color(0xFF9CA3AF),
            ),
            const SizedBox(width: 6),
            Text(
              'No Photo',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      );
    }

    // Determine the image URL - if it's already a full URL (Cloudinary), use it directly
    // Otherwise, prepend the API base URL
    final imageUrl = challanPath.startsWith('http')
        ? challanPath
        : '${AppConstants.apiBaseUrl}/$challanPath';

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (dialogContext) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 3 / 4,
                        child: InteractiveViewer(
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image, size: 48, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text('Unable to load photo'),
                                  ],
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.photo_camera,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              'View Photo',
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportToExcel(MaterialReceiptDetailProvider provider, {bool openOnly = false, bool shareOnly = false}) async {
    try {
      // Create Excel file
      final excelFile = excel.Excel.createExcel();
      final sheet = excelFile['Material Receipt Analysis'];

      // Add headers
      final headers = [
        'Receipt ID',
        'Receipt Number',
        'Receipt Date',
        'Site ID',
        'Site Name',
        'Vendor ID',
        'Vendor Name',
        'Material ID',
        'Material Name',
        'Quantity',
        'Rate',
        'GST',
        'Amount',
        'Challan Number',
        'Challan Date',
        'Vehicle Number',
        'Remarks',
        'Created Date',
        'Modified Date',
      ];

      // Add header row
      for (var i = 0; i < headers.length; i++) {
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value = excel.TextCellValue(headers[i]);
      }

      // Add data rows
      for (var i = 0; i < provider.receipts.length; i++) {
        final receipt = provider.receipts[i];
        final rowIndex = i + 1;

        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex)).value = excel.IntCellValue(receipt.receiptID);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.receiptNumber);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.receiptDate.toIso8601String());
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex)).value = excel.IntCellValue(receipt.siteID);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.siteName ?? '');
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex)).value = excel.IntCellValue(receipt.vendorID);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.vendorName ?? '');
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowIndex)).value = excel.IntCellValue(receipt.materialID);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.materialName ?? '');
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: rowIndex)).value = excel.DoubleCellValue(receipt.quantity);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: rowIndex)).value = excel.DoubleCellValue(receipt.rate);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 11, rowIndex: rowIndex)).value = excel.DoubleCellValue(receipt.gst);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 12, rowIndex: rowIndex)).value = excel.DoubleCellValue(receipt.amount);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 13, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.challanNumber);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 14, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.challanDate.toIso8601String());
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 15, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.vehicleNumber);
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 16, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.remarks ?? '');
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 17, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.createdDate.toIso8601String());
        sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: 18, rowIndex: rowIndex)).value = excel.TextCellValue(receipt.modifiedDate.toIso8601String());
      }

      // Save file with unique timestamp
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'material_receipt_analysis_$timestamp.xlsx';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      final bytes = excelFile.encode();
      await file.writeAsBytes(bytes!);

      if (shareOnly) {
        // Share the file
        await Share.shareXFiles([XFile(filePath)], text: 'Material Receipt Analysis Report');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Report shared successfully'),
              backgroundColor: const Color(0xFF10B981),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        // Open the file
        final result = await OpenFile.open(filePath);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Report downloaded successfully'),
              backgroundColor: const Color(0xFF10B981),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate report: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
