import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:iconly/iconly.dart';

import 'dart:ui';

import 'package:provider/provider.dart';

import 'package:http/http.dart' as http;

import 'package:enc/features/home/domain/models/site_data.dart';

import '../../data/repositories/material_receipt_repository_impl.dart';

import '../../data/datasources/material_receipt_remote_data_source.dart';

import '../../data/models/material_receipt_model.dart';

import 'material_receipt_provider.dart';

import 'material_receipt_analysis_detail_screen.dart';

import 'material_receipt_analysis_provider.dart';

import '../../data/repositories/material_receipt_analysis_repository_impl.dart';

import '../../data/datasources/material_receipt_analysis_remote_data_source.dart';

import '../../data/models/material_receipt_analysis_model.dart';

import 'material_receipt_grouped_analysis_provider.dart';

import 'vendor_wise_analysis_screen.dart';

import '../../data/repositories/material_receipt_grouped_analysis_repository_impl.dart';

import '../../data/datasources/material_receipt_grouped_analysis_remote_data_source.dart';

import '../../data/models/material_receipt_grouped_analysis_model.dart';

import '../../../materials/presentation/add_material_receipt/add_material_receipt_screen.dart';

import '../../../materials/presentation/edit_material_receipt/edit_material_receipt_screen.dart';

import '../../../../app/constants/app_constants.dart';

import '../../../../app/widgets/top_success_banner.dart';

import '../../../materials/domain/repositories/material_repository.dart';

import '../../../materials/data/repositories/material_repository_impl.dart';

import '../../../materials/data/datasources/material_remote_data_source.dart';

import '../../../materials/domain/entities/material.dart' as mat;

import '../../../vendors/domain/repositories/vendor_repository.dart';

import '../../../vendors/data/repositories/vendor_repository_impl.dart';

import '../../../vendors/data/datasources/vendor_remote_data_source.dart';

import '../../../vendors/domain/entities/vendor.dart';

class SiteEntriesScreen extends StatefulWidget {
  const SiteEntriesScreen({super.key, required this.site});

  final SiteData site;

  @override
  State<SiteEntriesScreen> createState() => _SiteEntriesScreenState();
}

class _SiteEntriesScreenState extends State<SiteEntriesScreen> {
  final PageController _pageController = PageController();

  final ScrollController _scrollController = ScrollController();

  late MaterialReceiptProvider _materialReceiptProvider;
  late MaterialReceiptAnalysisProvider _analysisProvider;
  late MaterialReceiptGroupedAnalysisProvider _groupedAnalysisProvider;
  late MaterialRepository _materialRepository;
  late VendorRepository _vendorRepository;
  List<mat.Material> _materials = [];

  // Search related
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  bool _isDeleting = false;

  late MaterialReceiptRepositoryImpl _receiptRepository;
  double? _siteTotalExpense;
  bool _isSiteTotalLoading = true;

  // Analysis drawer related
  String? _selectedAnalysisVendor;
  String? _selectedAnalysisMaterial;
  DateTime? _analysisStartDate;
  DateTime? _analysisEndDate;
  List<Vendor> _analysisVendors = [];
  List<mat.Material> _analysisMaterials = [];
  bool _isAnalysisDataLoading = true;
  bool _isAnalyzing = false;
  bool _showAnalysisResults = false;

  String _getUnitDisplay(Map<String, dynamic> entry) {
    // First check if unit is already in the entry
    if (entry['Unit'] != null && entry['Unit'].toString().isNotEmpty) {
      return ' (${entry['Unit']})';
    }
    if (entry['unit'] != null && entry['unit'].toString().isNotEmpty) {
      return ' (${entry['unit']})';
    }

    // If not, try to get it from materials list using materialID
    final materialID = entry['materialID'] as int?;
    if (materialID != null && _materials.isNotEmpty) {
      final material = _materials.firstWhere(
        (m) => m.materialID == materialID,
        orElse: () => _materials[0],
      );
      if (material.unitName != null && material.unitName!.isNotEmpty) {
        return ' (${material.unitName})';
      }
    }

    // If materialID not available, try matching by material name
    final materialName = entry['Material name'] as String?;
    if (materialName != null &&
        materialName.isNotEmpty &&
        _materials.isNotEmpty) {
      final material = _materials.firstWhere(
        (m) => m.materialName == materialName,
        orElse: () => _materials[0],
      );
      if (material.unitName != null && material.unitName!.isNotEmpty) {
        return ' (${material.unitName})';
      }
    }

    return '';
  }

  Widget _buildTotalExpenseBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_isSiteTotalLoading)
            _buildSkeletonBox(height: 44, width: 44)
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: _isSiteTotalLoading
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSkeletonBox(height: 12, width: 90),
                      const SizedBox(height: 6),
                      _buildSkeletonBox(height: 22, width: 140),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Expense',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${_siteTotalExpense!.toStringAsFixed(2)}',
                        style: GoogleFonts.aBeeZee(
                          fontSize: 20,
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

  Widget _buildAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analysis',
          style: GoogleFonts.aBeeZee(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildAnalysisTile(
                title: 'All Analysis',
                icon: Icons.groups_outlined,
                iconColor: const Color(0xFF3B82F6),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VendorWiseAnalysisScreen(
                        site: widget.site,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalysisTile({
    required String title,
    required IconData icon,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.aBeeZee(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF14110E),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Color(0xFF6B7280),
            size: 16,
          ),
        ],
      ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    _initializeProvider();

    _setupScrollListener();
  }

  void _initializeProvider() {
    final remoteDataSource = MaterialReceiptRemoteDataSourceImpl(
      client: http.Client(),
    );

    _receiptRepository = MaterialReceiptRepositoryImpl(
      remoteDataSource: remoteDataSource,
    );

    _materialReceiptProvider = MaterialReceiptProvider(
      repository: _receiptRepository,
    );

    _materialReceiptProvider.loadReceipts(
      refresh: true,
      siteID: widget.site.siteID,
    );

    _loadSiteTotalExpense();

    // Initialize material repository
    final materialRemoteDataSource = MaterialRemoteDataSourceImpl(
      client: http.Client(),
    );
    _materialRepository = MaterialRepositoryImpl(
      remoteDataSource: materialRemoteDataSource,
    );
    _fetchMaterials();

    // Initialize vendor repository
    final vendorRemoteDataSource = VendorRemoteDataSourceImpl();
    _vendorRepository = VendorRepositoryImpl(vendorRemoteDataSource);
    _fetchAnalysisData();

    // Initialize analysis provider
    final analysisRemoteDataSource =
        MaterialReceiptAnalysisRemoteDataSourceImpl(client: http.Client());
    final analysisRepository = MaterialReceiptAnalysisRepositoryImpl(
      remoteDataSource: analysisRemoteDataSource,
    );
    _analysisProvider = MaterialReceiptAnalysisProvider(
      repository: analysisRepository,
    );

    // Initialize grouped analysis provider
    final groupedAnalysisRemoteDataSource =
        MaterialReceiptGroupedAnalysisRemoteDataSourceImpl(
          client: http.Client(),
        );
    final groupedAnalysisRepository =
        MaterialReceiptGroupedAnalysisRepositoryImpl(
          remoteDataSource: groupedAnalysisRemoteDataSource,
        );
    _groupedAnalysisProvider = MaterialReceiptGroupedAnalysisProvider(
      repository: groupedAnalysisRepository,
    );

    // Listen to provider changes to update unit info when receipts are loaded
    _materialReceiptProvider.addListener(_onReceiptsChanged);
  }

  Future<void> _loadSiteTotalExpense() async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final total = await _receiptRepository.getSiteTotalAmount(
          siteId: widget.site.siteID,
        );
        if (mounted) {
          setState(() {
            _siteTotalExpense = total;
            _isSiteTotalLoading = false;
          });
        }
        return;
      } catch (e) {
        print('Site Total Expense Error (attempt ${attempt + 1}): $e');
        if (attempt == 1) {
          if (mounted) {
            setState(() {
              _isSiteTotalLoading = false;
            });
          }
          return;
        }
        await Future.delayed(const Duration(seconds: 1));
      }
    }
  }

  void _onReceiptsChanged() {
    if (_materials.isNotEmpty && _materialReceiptProvider.receipts.isNotEmpty) {
      _updateReceiptsWithUnitInfo();
    }
  }

  Future<void> _fetchMaterials() async {
    try {
      final materials = await _materialRepository.getMaterials();
      if (!mounted) return;
      setState(() {
        _materials = materials
            .map(
              (m) => mat.Material(
                materialID: m.materialID,
                materialName: m.materialName,
                materialCode: m.materialCode,
                description: m.description,
                unitID: m.unitID,
                unitName: m.unitName,
                category: m.category,
                isActive: m.isActive,
                createdDate: m.createdDate,
                modifiedDate: m.modifiedDate,
              ),
            )
            .toList();
      });
      // After materials are loaded, update receipts with unit information
      _updateReceiptsWithUnitInfo();
    } catch (e) {}
  }

  Future<void> _fetchAnalysisData() async {
    try {
      final vendors = await _vendorRepository.getVendors();
      final materials = await _materialRepository.getMaterials();
      if (!mounted) return;
      setState(() {
        _analysisVendors = vendors;
        _analysisMaterials = materials
            .map(
              (m) => mat.Material(
                materialID: m.materialID,
                materialName: m.materialName,
                materialCode: m.materialCode,
                description: m.description,
                unitID: m.unitID,
                unitName: m.unitName,
                category: m.category,
                isActive: m.isActive,
                createdDate: m.createdDate,
                modifiedDate: m.modifiedDate,
              ),
            )
            .toList();
        _isAnalysisDataLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalysisDataLoading = false;
        });
      }
    }
  }

  void _updateReceiptsWithUnitInfo() {
    if (_materials.isEmpty || _materialReceiptProvider.receipts.isEmpty) return;

    final updatedReceipts = _materialReceiptProvider.receipts
        .map<MaterialReceiptModel>((receipt) {
          // Try to find material by matching materialID from the receipt
          mat.Material? material;

          if (receipt.materialID != null) {
            material = _materials.firstWhere(
              (m) => m.materialID == receipt.materialID,
              orElse: () {
                return _materials.firstWhere(
                  (m) => m.materialName == receipt.materialName,
                  orElse: () => mat.Material(
                    materialID: 0,
                    materialName: '',
                    materialCode: '',
                    description: '',
                    unitID: 0,
                    unitName: '',
                    category: '',
                    isActive: false,
                    createdDate: '',
                    modifiedDate: '',
                  ),
                );
              },
            );
          } else {
            // Fallback to matching by materialName if materialID is not available
            material = _materials.firstWhere(
              (m) => m.materialName == receipt.materialName,
              orElse: () => mat.Material(
                materialID: 0,
                materialName: '',
                materialCode: '',
                description: '',
                unitID: 0,
                unitName: '',
                category: '',
                isActive: false,
                createdDate: '',
                modifiedDate: '',
              ),
            );
          }

          return MaterialReceiptModel(
            materialReceiptID: receipt.materialReceiptID,
            receiptNumber: receipt.receiptNumber,
            vendorID: receipt.vendorID,
            vendorName: receipt.vendorName,
            materialName: receipt.materialName,
            materialID: receipt.materialID,
            unitID: receipt.unitID ?? material.unitID,
            unitSymbol: receipt.unitSymbol,
            quantity: receipt.quantity,
            unit: material.unitName.isNotEmpty
                ? material.unitName
                : receipt.unit,
            unitName: receipt.unitName?.isNotEmpty == true
                ? receipt.unitName
                : (material.unitName.isNotEmpty ? material.unitName : null),
            rate: receipt.rate,
            gst: receipt.gst,
            amount: receipt.amount,
            vehicleNo: receipt.vehicleNo,
            challanPhoto: receipt.challanPhoto,
            challanPhotoPath: receipt.challanPhotoPath,
            challanNumber: receipt.challanNumber,
            challanDate: receipt.challanDate,
            invoiceNumber: receipt.invoiceNumber,
            invoiceDate: receipt.invoiceDate,
            receiptDate: receipt.receiptDate,
            receivedByPerson: receipt.receivedByPerson,
            remarks: receipt.remarks,
            isApproved: receipt.isApproved,
            approvedByUserID: receipt.approvedByUserID,
            approvedDate: receipt.approvedDate,
            createdByUserID: receipt.createdByUserID,
            modifiedByUserID: receipt.modifiedByUserID,
            modifiedDate: receipt.modifiedDate,
            siteID: receipt.siteID,
            siteName: receipt.siteName,
            createdAt: receipt.createdAt,
          );
        })
        .toList();

    _materialReceiptProvider.receipts = updatedReceipts;
  }

  void _onSearchChanged(String query) {
    // Cancel previous timer
    _debounceTimer?.cancel();

    setState(() {}); // Trigger rebuild to hide/show quick analysis cards

    if (query.isEmpty) {
      _materialReceiptProvider.clearSearch();
      return;
    }

    // Set new timer with 500ms debounce
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _materialReceiptProvider.searchReceipts(
        keyword: query,
        refresh: true,
        siteId: widget.site.siteID,
      );
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _materialReceiptProvider.loadMoreReceipts();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();

    _scrollController.dispose();

    _materialReceiptProvider.removeListener(_onReceiptsChanged);

    _debounceTimer?.cancel();
    _searchController.dispose();

    super.dispose();
  }

  List<Map<String, dynamic>> get entries => _materialReceiptProvider.entries;

  Widget _buildSkeletonLoader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),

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
            // Top Row: Material Name + Amount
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

                const SizedBox(width: 12),

                _buildSkeletonBox(height: 28, width: 60),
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
                    child: _buildSkeletonBox(
                      height: 32,
                      width: double.infinity,
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),

                  Expanded(
                    child: _buildSkeletonBox(
                      height: 32,
                      width: double.infinity,
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),

                  Expanded(
                    child: _buildSkeletonBox(
                      height: 32,
                      width: double.infinity,
                    ),
                  ),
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

            const SizedBox(height: 12),

            // Footer Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                _buildSkeletonBox(height: 12, width: 80),

                _buildSkeletonBox(height: 24, width: 50),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double height,
    required double width,
    bool isCircle = false,
  }) {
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
          colors: [Colors.grey[300]!, Colors.grey[200]!, Colors.grey[300]!],

          stops: const [0.0, 0.5, 1.0],

          begin: Alignment.centerLeft,

          end: Alignment.centerRight,
        ).createShader(bounds);
      },

      child: const ColoredBox(color: Colors.white),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: <Widget>[
          const Icon(Icons.error_outline, size: 64, color: Colors.red),

          const SizedBox(height: 16),

          Text(
            message,

            style: GoogleFonts.aBeeZee(fontSize: 16, color: Colors.grey[700]),

            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: () {
              _materialReceiptProvider.loadReceipts(
                siteID: widget.site.siteID,
                refresh: true,
              );
              _loadSiteTotalExpense();
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),

              foregroundColor: const Color(0xFF14110E),
            ),

            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView({required bool hasSearchQuery}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: <Widget>[
          const Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),

          const SizedBox(height: 16),

          Text(
            hasSearchQuery
                ? 'No matching material receipts found'
                : 'No material receipts found',

            style: GoogleFonts.aBeeZee(
              fontSize: 18,

              fontWeight: FontWeight.w600,

              color: Colors.grey[700],
            ),
          ),

          const SizedBox(height: 8),

          Text(
            hasSearchQuery
                ? 'Try searching with different criteria'
                : 'Add your first material receipt to get started',

            style: GoogleFonts.aBeeZee(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _materialReceiptProvider,

      child: Consumer<MaterialReceiptProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            extendBody: true,

            backgroundColor: Color(0xFFECE8E7),

            body: Container(
              decoration: const BoxDecoration(color: Color(0xFFECE8E7)),

              child: SafeArea(
                top: true,

                bottom: false,

                child: SingleChildScrollView(
                  controller: _scrollController,

                  physics: const BouncingScrollPhysics(),

                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 16,

                      right: 16,

                      top: 10,

                      bottom: 28,
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        if (!_showAnalysisResults) _buildSearchBar(),

                        if (!_showAnalysisResults) const SizedBox(height: 16),

                        if (_isSiteTotalLoading || _siteTotalExpense != null) ...[
                          _buildTotalExpenseBox(),
                          const SizedBox(height: 16),
                        ],

                        _buildAnalysisSection(),

                        const SizedBox(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _showAnalysisResults
                                  ? 'Analysis Results'
                                  : 'Material Details',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            if (_showAnalysisResults)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _showAnalysisResults = false;
                                    _groupedAnalysisProvider.reset();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Close',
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

                        const SizedBox(height: 12),

                        _buildContent(provider),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            bottomNavigationBar: Padding(
              padding: const EdgeInsets.fromLTRB(80, 0, 80, 15),

              child: ClipRRect(
                borderRadius: BorderRadius.circular(1000),

                child: Container(
                  height: 75,

                  decoration: BoxDecoration(
                    color: const Color(0xFF333333),

                    borderRadius: BorderRadius.circular(30),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                    children: [
                      _buildNavbarItem(
                        IconlyBold.home,
                        onTap: () => Navigator.pop(context),
                      ),

                      _buildNavbarItem(
                        Icons.add,
                        isAddIcon: true,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (context) =>
                                  AddMaterialReceiptScreen(site: widget.site),
                            ),
                          );

                          if (result == true) {
                            // Refresh the material receipts list

                            _materialReceiptProvider.loadReceipts(
                              refresh: true,
                              siteID: widget.site.siteID,
                            );
                            _loadSiteTotalExpense();
                          }
                        },
                      ),

                      _buildNavbarItem(IconlyBold.document, isYellow: true),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(MaterialReceiptProvider provider) {
    // Show analysis results if available
    if (_showAnalysisResults) {
      return _buildAnalysisResults();
    }

    // Loading state - show skeleton loader

    if (provider.isLoading && provider.entries.isEmpty) {
      return Column(
        children: [
          _buildSkeletonLoader(),

          const SizedBox(height: 16),

          _buildSkeletonLoader(),

          const SizedBox(height: 16),

          _buildSkeletonLoader(),
        ],
      );
    }

    // Error state - show error view

    if (provider.errorMessage != null &&
        provider.entries.isEmpty &&
        !provider.isLoading) {
      return _buildErrorView(
        provider.errorMessage ??
            'Failed to fetch material receipts. Please try again.',
      );
    }

    // Empty state - show empty view

    if (provider.entries.isEmpty &&
        !provider.isLoading &&
        provider.errorMessage == null) {
      return _buildEmptyView(hasSearchQuery: false);
    }

    // Success state - show list of entries

    return Column(
      children: [
        for (int i = 0; i < provider.entries.length; i++)
          Column(
            children: [
              _buildEntryCard(entries[i]),

              if (i < provider.entries.length - 1) const SizedBox(height: 12),
            ],
          ),

        if (provider.isLoadingMore) ...[
          const SizedBox(height: 16),

          _buildSkeletonLoader(),
        ],

        // Space for floating bottom navbar (75 + 15 bottom padding)
        const SizedBox(height: 100),
      ],
    );
  }

  String _formatAmount(dynamic value) {
    if (value is num) return value.toStringAsFixed(2);
    final s = value?.toString() ?? '';
    final n = double.tryParse(s);
    return n != null ? n.toStringAsFixed(2) : (s.isEmpty ? '0.00' : s);
  }

  String _formatQty(dynamic value) {
    if (value is num) {
      return value == value.roundToDouble()
          ? value.toInt().toString()
          : value.toString();
    }
    return value?.toString() ?? '';
  }

  String _formatDateOnly(dynamic iso) {
    if (iso == null) return 'N/A';
    final s = iso.toString();
    if (s.length >= 10) {
      final d = s.substring(0, 10);
      return '${d.substring(8, 10)}-${d.substring(5, 7)}-${d.substring(0, 4)}';
    }
    return s;
  }

  String _displayVal(dynamic v, {String fallback = 'N/A'}) {
    if (v == null) return fallback;
    final str = v.toString();
    return str.isEmpty ? fallback : str;
  }

  Widget _kvRow(String label, dynamic value, {bool isDate = false}) {
    final display = isDate ? _formatDateOnly(value) : _displayVal(value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.aBeeZee(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
              ),
            ),
          ),
          Expanded(
            child: Text(
              display,
              style: GoogleFonts.aBeeZee(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitleWidget(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Text(
        title,
        style: GoogleFonts.aBeeZee(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF6B7280),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.aBeeZee(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.aBeeZee(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF14110E),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildEntryCard(Map<String, dynamic> entry) {
    final receiptId =
        (entry['receiptID'] as int?) ??
        (entry['materialReceiptID'] as int?) ??
        (entry['id'] as int?);

    final materialName = _displayVal(
      entry['materialName'],
      fallback: 'Material',
    );
    final unitName = _displayVal(entry['unitName'], fallback: '');
    final unitSymbol = _displayVal(entry['unitSymbol'], fallback: '');
    final qtyUnit = unitSymbol.isNotEmpty ? unitSymbol : unitName;
    final vendorName = _displayVal(entry['vendorName'], fallback: '');
    final vehicleNumber = _displayVal(entry['vehicleNumber'], fallback: '');
    final receivedBy = _displayVal(entry['receivedByPerson'], fallback: '');
    final remarks = _displayVal(entry['remarks'], fallback: '');
    final challanPath = entry['challanPhoto']?.toString();
    final hasChallan =
        challanPath != null &&
        challanPath.isNotEmpty &&
        challanPath != 'Not Available';

    Widget statDivider() =>
        Container(height: 1, color: const Color(0xFFE5E5E5));

    return GestureDetector(
      onTap: () => _showReceiptDetailsSheet(entry),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F4F3),
          borderRadius: BorderRadius.circular(20),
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
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: total amount + menu
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '₹${_formatAmount(entry['amount'])}',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    color: const Color(0xFFF7F3F2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8E7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.more_vert,
                        size: 20,
                        color: Color(0xFF14110E),
                      ),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        if (receiptId != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditMaterialReceiptScreen(
                                receiptId: receiptId,
                                site: widget.site,
                              ),
                            ),
                          ).then((result) {
                            if (result == true) {
                              _materialReceiptProvider.loadReceipts(
                                refresh: true,
                                siteID: widget.site.siteID,
                              );
                              _loadSiteTotalExpense();
                            }
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Receipt ID not found'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } else if (value == 'delete') {
                        if (receiptId != null) {
                          _showDeleteConfirmationDialog(receiptId);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Receipt ID not found'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit,
                              size: 20,
                              color: Color(0xFF14110E),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Edit',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF14110E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete,
                              size: 20,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Material name + unit
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECE8E7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      size: 20,
                      color: Color(0xFF14110E),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          materialName,
                          style: GoogleFonts.aBeeZee(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (vendorName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            vendorName,
                            style: GoogleFonts.aBeeZee(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quantity / Rate / GST — stacked rows
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECE8E7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildStatItem(
                      icon: Icons.layers_outlined,
                      label: 'Qty',
                      value:
                          '${_formatQty(entry['quantity'])}${qtyUnit.isNotEmpty ? ' $qtyUnit' : ''}',
                    ),
                    const SizedBox(height: 8),
                    statDivider(),
                    const SizedBox(height: 8),
                    _buildStatItem(
                      icon: Icons.sell_outlined,
                      label: 'Rate',
                      value: '₹${_formatAmount(entry['rate'])}',
                    ),
                    const SizedBox(height: 8),
                    statDivider(),
                    const SizedBox(height: 8),
                    _buildStatItem(
                      icon: Icons.percent,
                      label: 'GST',
                      value: '${_formatQty(entry['gst'])}%',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Footer: vehicle/received-by row, then date + challan button
              Container(height: 1, color: const Color(0xFFE5E5E5)),
              const SizedBox(height: 8),
              if (vehicleNumber.isNotEmpty || receivedBy.isNotEmpty) ...[
                Row(
                  children: [
                    if (vehicleNumber.isNotEmpty) ...[
                      Icon(
                        Icons.directions_car_outlined,
                        size: 15,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          vehicleNumber,
                          style: GoogleFonts.aBeeZee(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4B5563),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    if (receivedBy.isNotEmpty) ...[
                      if (vehicleNumber.isNotEmpty) const SizedBox(width: 12),
                      Icon(
                        Icons.person_outline,
                        size: 15,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          receivedBy,
                          style: GoogleFonts.aBeeZee(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4B5563),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (remarks.isNotEmpty) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sticky_note_2_outlined,
                      size: 15,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        remarks,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDateOnly(entry['createdDate']),
                    style: GoogleFonts.aBeeZee(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  if (hasChallan)
                    _buildChallanButton(context, challanPath)
                  else
                    Opacity(
                      opacity: 0.5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9CA3AF),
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
                              'View Challan',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }

  void _showReceiptDetailsSheet(Map<String, dynamic> entry) {
    final challanPath = entry['challanPhoto']?.toString();
    final materialName = _displayVal(
      entry['materialName'],
      fallback: 'Material',
    );
    final unitName = _displayVal(entry['unitName'], fallback: '');
    final unitSymbol = _displayVal(entry['unitSymbol'], fallback: '');
    final unitParts = [
      unitName,
      unitSymbol,
    ].where((e) => e.isNotEmpty).toList();
    final unitText = unitParts.isEmpty
        ? ''
        : (unitParts.length > 1
              ? '${unitParts[0]} (${unitParts[1]})'
              : unitParts[0]);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF8F4F3),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECE8E7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          size: 22,
                          color: Color(0xFF14110E),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              materialName,
                              style: GoogleFonts.aBeeZee(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            if (unitText.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                unitText,
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '₹${_formatAmount(entry['amount'])}',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  _sectionTitleWidget('RECEIPT'),
                  _kvRow('Receipt No', entry['receiptNumber']),
                  _kvRow('Receipt Date', entry['receiptDate'], isDate: true),
                  _kvRow('Receipt ID', entry['receiptID']),

                  _sectionTitleWidget('MATERIAL & SITE'),
                  _kvRow('Material', materialName),
                  _kvRow('Material ID', entry['materialID']),
                  if (unitText.isNotEmpty) _kvRow('Unit', unitText),
                  _kvRow('Unit ID', entry['unitID']),
                  _kvRow('Site', entry['siteName']),
                  _kvRow('Site ID', entry['siteID']),

                  _sectionTitleWidget('VENDOR & TRANSPORT'),
                  _kvRow('Vendor', entry['vendorName']),
                  _kvRow('Vendor ID', entry['vendorID']),
                  _kvRow('Vehicle No', entry['vehicleNumber']),
                  _kvRow('Received By', entry['receivedByPerson']),

                  _sectionTitleWidget('INVOICE & CHALLAN'),
                  _kvRow('Invoice No', entry['invoiceNumber']),
                  _kvRow('Invoice Date', entry['invoiceDate'], isDate: true),
                  _kvRow('Challan No', entry['challanNumber']),
                  _kvRow('Challan Date', entry['challanDate'], isDate: true),

                  _sectionTitleWidget('QUANTITY & AMOUNT'),
                  _kvRow('Quantity', entry['quantity']),
                  _kvRow('Rate', '₹${_formatAmount(entry['rate'])}'),
                  _kvRow('GST', '${_formatQty(entry['gst'])}%'),
                  _kvRow('Amount', '₹${_formatAmount(entry['amount'])}'),

                  _sectionTitleWidget('APPROVAL & AUDIT'),
                  _kvRow(
                    'Approved',
                    entry['isApproved'] == true ? 'Yes' : 'No',
                  ),
                  _kvRow('Approved By (User ID)', entry['approvedByUserID']),
                  _kvRow('Approved Date', entry['approvedDate'], isDate: true),
                  _kvRow('Created By (User ID)', entry['createdByUserID']),
                  _kvRow('Created Date', entry['createdDate'], isDate: true),
                  _kvRow('Modified By (User ID)', entry['modifiedByUserID']),
                  _kvRow('Modified Date', entry['modifiedDate'], isDate: true),

                  if ((entry['remarks'] ?? '').toString().isNotEmpty) ...[
                    _sectionTitleWidget('REMARKS'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8E7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Text(
                        entry['remarks'].toString(),
                        style: GoogleFonts.aBeeZee(
                          fontSize: 12,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildChallanButton(sheetContext, challanPath),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),

        child: Container(
          height: 52,

          padding: const EdgeInsets.symmetric(horizontal: 14),

          decoration: BoxDecoration(
            color: const Color(0xFFF8F4F3),

            borderRadius: BorderRadius.circular(18),

            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),

          child: Row(
            children: [
              const Icon(
                IconlyLight.search,
                size: 20,
                color: Color(0xFF14110E),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: TextField(
                  controller: _searchController,

                  decoration: InputDecoration(
                    isCollapsed: true,

                    border: InputBorder.none,

                    hintText: 'Search Materials...',

                    hintStyle: TextStyle(
                      color: Colors.black45,

                      fontSize: 14,

                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  onChanged: _onSearchChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavbarItem(
    IconData icon, {
    bool isAddIcon = false,
    bool isYellow = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 60,

        height: 60,

        decoration: BoxDecoration(
          color: isAddIcon ? Colors.white : Colors.transparent,

          border: isAddIcon
              ? null
              : Border.all(color: Colors.white.withOpacity(0.3), width: 2),

          borderRadius: BorderRadius.circular(1000),
        ),

        child: Icon(
          icon,

          color: isAddIcon
              ? Colors.black
              : (isYellow
                    ? const Color(0xFFF07832)
                    : Colors.white.withOpacity(0.6)),

          size: isAddIcon ? 32 : 24,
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

            fontWeight: FontWeight.w500,

            color: Colors.grey[500],
          ),
        ),

        const SizedBox(height: 3),

        Text(
          value,

          style: GoogleFonts.aBeeZee(
            fontSize: 13,

            fontWeight: FontWeight.w600,

            color: Colors.black,
          ),

          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);

      return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    } catch (e) {
      return dateTime;
    }
  }

  void _showDeleteConfirmationDialog(int receiptId) {
    setState(() {
      _isDeleting = false;
    });

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Delete Material Receipt?',
            style: GoogleFonts.aBeeZee(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF14110E),
            ),
          ),
          content: Text(
            'Are you sure you want to delete this material receipt?',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF14110E),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
            StatefulBuilder(
              builder: (buttonContext, setState) {
                return ElevatedButton(
                  onPressed: _isDeleting
                      ? null
                      : () async {
                          setState(() {
                            _isDeleting = true;
                          });
                          Navigator.pop(dialogContext);

                          try {
                            await _materialReceiptProvider.deleteReceipt(
                              receiptId,
                            );
                            if (mounted) {
                              setState(() {
                                _isDeleting = false;
                              });
                            }

                            if (mounted) {
                              showTopSuccessBanner(
                                context,
                                'Material Receipt deleted successfully',
                              );
                              _loadSiteTotalExpense();
                            }
                          } catch (e) {
                            if (mounted) {
                              setState(() {
                                _isDeleting = false;
                              });
                              String errorMessage = e
                                  .toString()
                                  .replaceFirst('Exception: ', '');
                              if (errorMessage.isEmpty) {
                                errorMessage =
                                    'Failed to delete material receipt';
                              }
                              showTopErrorBanner(
                                context,
                                'Failed to delete: $errorMessage',
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: _isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          'Delete',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildChallanButton(BuildContext context, String? challanPath) {
    // Check if challanPath is null, empty, or "Not Available"
    if (challanPath == null ||
        challanPath.isEmpty ||
        challanPath == 'Not Available') {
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
                                    Icon(
                                      Icons.broken_image,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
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
            const Icon(Icons.photo_camera, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              'View Challan',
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

  void _showAnalysisDrawer() {
    // Reset analysis form fields
    setState(() {
      _selectedAnalysisVendor = null;
      _selectedAnalysisMaterial = null;
      _analysisStartDate = null;
      _analysisEndDate = null;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.77,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Material Analysis',
                          style: GoogleFonts.aBeeZee(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Form fields
                  Expanded(
                    child: _isAnalysisDataLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Vendor Dropdown
                                Text(
                                  'Select Vendor',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      dropdownColor: Colors.white,
                                      value: _selectedAnalysisVendor,
                                      hint: Text(
                                        'Select Vendor',
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      isExpanded: true,
                                      items: [
                                        DropdownMenuItem<String>(
                                          value: null,
                                          child: Text(
                                            'All Vendors',
                                            style: GoogleFonts.aBeeZee(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        ..._analysisVendors.map((vendor) {
                                          return DropdownMenuItem<String>(
                                            value: vendor.vendorName,
                                            child: Text(
                                              vendor.vendorName,
                                              style: GoogleFonts.aBeeZee(
                                                fontSize: 14,
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                      onChanged: (value) {
                                        setModalState(() {
                                          _selectedAnalysisVendor = value;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Material Dropdown
                                Text(
                                  'Select Material',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      dropdownColor: Colors.white,
                                      value: _selectedAnalysisMaterial,
                                      hint: Text(
                                        'Select Material',
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      isExpanded: true,
                                      items: [
                                        DropdownMenuItem<String>(
                                          value: null,
                                          child: Text(
                                            'All Materials',
                                            style: GoogleFonts.aBeeZee(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        ..._analysisMaterials.map((material) {
                                          return DropdownMenuItem<String>(
                                            value: material.materialName,
                                            child: Text(
                                              material.materialName,
                                              style: GoogleFonts.aBeeZee(
                                                fontSize: 14,
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                      onChanged: (value) {
                                        setModalState(() {
                                          _selectedAnalysisMaterial = value;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Start Date
                                Text(
                                  'Start Date',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _analysisStartDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now(),
                                      builder: (context, child) {
                                        return Theme(
                                          data: ThemeData.light().copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Colors.black,
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Colors.black,
                                                ),
                                            dialogBackgroundColor: Colors.white,
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        _analysisStartDate = picked;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 20,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          _analysisStartDate != null
                                              ? '${_analysisStartDate!.day}/${_analysisStartDate!.month}/${_analysisStartDate!.year}'
                                              : 'Select Start Date',
                                          style: GoogleFonts.aBeeZee(
                                            fontSize: 14,
                                            color: _analysisStartDate != null
                                                ? Colors.black
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // End Date
                                Text(
                                  'End Date',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _analysisEndDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now(),
                                      builder: (context, child) {
                                        return Theme(
                                          data: ThemeData.light().copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Colors.black,
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Colors.black,
                                                ),
                                            dialogBackgroundColor: Colors.white,
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );
                                    if (picked != null) {
                                      setModalState(() {
                                        _analysisEndDate = picked;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 20,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          _analysisEndDate != null
                                              ? '${_analysisEndDate!.day}/${_analysisEndDate!.month}/${_analysisEndDate!.year}'
                                              : 'Select End Date',
                                          style: GoogleFonts.aBeeZee(
                                            fontSize: 14,
                                            color: _analysisEndDate != null
                                                ? Colors.black
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                  ),
                  // Analysis Button
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isAnalyzing
                            ? null
                            : () => _performAnalysis(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF020202),
                          disabledBackgroundColor: const Color(0xFF9CA3AF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isAnalyzing
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Analyze',
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _performAnalysis(BuildContext context) async {
    // Get vendor ID from selected vendor name
    int? vendorID;
    if (_selectedAnalysisVendor != null) {
      final vendor = _analysisVendors.firstWhere(
        (v) => v.vendorName == _selectedAnalysisVendor,
        orElse: () => _analysisVendors[0],
      );
      vendorID = vendor.vendorID;
    }

    // Get material ID from selected material name
    int? materialID;
    if (_selectedAnalysisMaterial != null) {
      final material = _analysisMaterials.firstWhere(
        (m) => m.materialName == _selectedAnalysisMaterial,
        orElse: () => _analysisMaterials[0],
      );
      materialID = material.materialID;
    }

    // Format dates
    String? startDate;
    if (_analysisStartDate != null) {
      startDate =
          '${_analysisStartDate!.year}-${_analysisStartDate!.month.toString().padLeft(2, '0')}-${_analysisStartDate!.day.toString().padLeft(2, '0')}';
    }

    String? endDate;
    if (_analysisEndDate != null) {
      endDate =
          '${_analysisEndDate!.year}-${_analysisEndDate!.month.toString().padLeft(2, '0')}-${_analysisEndDate!.day.toString().padLeft(2, '0')}';
    }

    setState(() {
      _isAnalyzing = true;
    });

    // Close the analysis drawer immediately
    Navigator.pop(context);

    // Show analysis results on main UI with loading state
    setState(() {
      _showAnalysisResults = true;
    });

    try {
      await _groupedAnalysisProvider.loadGroupedAnalysis(
        siteId: widget.site.siteID,
        vendorID: vendorID,
        materialID: materialID,
        startDate: startDate,
        endDate: endDate,
      );

      if (_groupedAnalysisProvider.analysisData != null) {}
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load analysis: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Widget _buildAnalysisResults() {
    return ChangeNotifierProvider.value(
      value: _groupedAnalysisProvider,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Combined Card: Filters + Summary
            Consumer<MaterialReceiptGroupedAnalysisProvider>(
              builder: (context, provider, child) {
                return _buildCombinedAnalysisCard(
                  totalAmount: provider.analysisData != null
                      ? '₹${provider.analysisData!.totalAmount.toStringAsFixed(2)}'
                      : '₹0.00',
                  totalQuantity: provider.analysisData != null
                      ? provider.analysisData!.totalQuantity.toStringAsFixed(0)
                      : '0',
                );
              },
            ),
            const SizedBox(height: 20),
            // Data List
            Consumer<MaterialReceiptGroupedAnalysisProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.analysisData == null) {
                  return Column(
                    children: [
                      _buildSkeletonLoader(),
                      const SizedBox(height: 16),
                      _buildSkeletonLoader(),
                      const SizedBox(height: 16),
                      _buildSkeletonLoader(),
                    ],
                  );
                }

                if (provider.errorMessage != null &&
                    provider.analysisData == null) {
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            provider.errorMessage!,
                            style: GoogleFonts.aBeeZee(
                              fontSize: 16,
                              color: Colors.grey[700],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.analysisData == null ||
                    provider.analysisData!.data.isEmpty) {
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.analytics_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No analysis data found',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your filters',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    ...provider.analysisData!.data.map((vendorData) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _buildVendorGroupCard(vendorData),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorGroupCard(GroupedVendorData vendorData) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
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
            // Vendor Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vendorData.vendorName,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              int? materialID;
                              if (_selectedAnalysisMaterial != null &&
                                  _analysisMaterials.isNotEmpty) {
                                try {
                                  materialID = _analysisMaterials
                                      .firstWhere(
                                        (m) =>
                                            m.materialName ==
                                            _selectedAnalysisMaterial,
                                      )
                                      .materialID;
                                } catch (e) {
                                  materialID = null;
                                }
                              }

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MaterialReceiptAnalysisDetailScreen(
                                        site: widget.site,
                                        vendorID: vendorData.vendorID,
                                        vendorName: vendorData.vendorName,
                                        materialID: materialID,
                                        materialName: _selectedAnalysisMaterial,
                                        startDate: _analysisStartDate,
                                        endDate: _analysisEndDate,
                                      ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B82F6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'View',
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '₹${vendorData.totalAmount.toStringAsFixed(2)}',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Vendor Summary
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
                    child: _buildCompactDetail(
                      'Total Qty',
                      vendorData.totalQuantity.toStringAsFixed(0),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: _buildCompactDetail(
                      'Materials',
                      '${vendorData.materials.length}',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Materials List
            Text(
              'Materials',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            ...vendorData.materials.map((material) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildMaterialItem(material),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialItem(GroupedMaterialData material) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  material.materialName,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${material.quantity.toStringAsFixed(0)}',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '₹${material.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.aBeeZee(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.aBeeZee(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCombinedAnalysisCard({
    required String totalAmount,
    required String totalQuantity,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF020202),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Applied Filters Section
          Text(
            'Applied Filters',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFC6FF34),
            ),
          ),
          const SizedBox(height: 8),
          _buildFilterRow('Vendor', _selectedAnalysisVendor ?? 'All'),
          const SizedBox(height: 4),
          _buildFilterRow('Material', _selectedAnalysisMaterial ?? 'All'),
          const SizedBox(height: 4),
          _buildFilterRow(
            'Start Date',
            _analysisStartDate != null
                ? '${_analysisStartDate!.day}/${_analysisStartDate!.month}/${_analysisStartDate!.year}'
                : 'All',
          ),
          const SizedBox(height: 4),
          _buildFilterRow(
            'End Date',
            _analysisEndDate != null
                ? '${_analysisEndDate!.day}/${_analysisEndDate!.month}/${_analysisEndDate!.year}'
                : 'All',
          ),
          const SizedBox(height: 16),
          // Total Amount Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: Color(0xFFC6FF34),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Total Amount',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC6FF34),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  totalAmount,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFC6FF34),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Total Quantity Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1D1D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.inventory_2,
                      color: Color(0xFFC6FF34),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Total Quantity',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC6FF34),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  totalQuantity,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFC6FF34),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: GoogleFonts.aBeeZee(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[400],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.aBeeZee(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisResultCard(MaterialReceiptAnalysisItem item) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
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
            // Top Row: Total Amount + Receipt Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '₹${item.amount.toStringAsFixed(2)}',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  '${item.receiptDate.day}/${item.receiptDate.month}/${item.receiptDate.year}',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 13,
                    color: Colors.grey[600],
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
                        item.materialName,
                        style: GoogleFonts.aBeeZee(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.vendorName,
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
                    child: _buildCompactDetail(
                      'Qty',
                      item.quantity.toStringAsFixed(2),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: _buildCompactDetail(
                      'Rate',
                      '₹${item.rate.toStringAsFixed(2)}',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: _buildCompactDetail(
                      'GST',
                      '${item.gst.toStringAsFixed(2)}%',
                    ),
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
                  child: Icon(
                    Icons.directions_car,
                    size: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.vehicleNumber,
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
                  child: Icon(
                    Icons.receipt_long,
                    size: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.receiptNumber,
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
          ],
        ),
      ),
    );
  }
}
