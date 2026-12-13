import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';
import 'package:http/http.dart' as http;

import '../../../home/domain/models/site_data.dart';
import '../../../materials/data/repositories/material_repository_impl.dart';
import '../../../materials/data/datasources/material_remote_data_source.dart';
import '../../data/repositories/material_receipt_repository_impl.dart';
import '../../data/datasources/material_receipt_remote_data_source.dart';
import '../../data/models/site_vendor_total_model.dart';
import 'vendor_materials_screen.dart';
import '../../../../app/widgets/search_selection_sheet.dart';
import '../../../../app/widgets/top_success_banner.dart';

class VendorWiseAnalysisScreen extends StatefulWidget {
  const VendorWiseAnalysisScreen({super.key, required this.site});

  final SiteData site;

  @override
  State<VendorWiseAnalysisScreen> createState() =>
      _VendorWiseAnalysisScreenState();
}

class _VendorWiseAnalysisScreenState extends State<VendorWiseAnalysisScreen> {
  String _selectedMaterial = 'All';
  int? _selectedMaterialId;
  late MaterialRepositoryImpl _materialRepository;
  late MaterialReceiptRepositoryImpl _receiptRepository;

  final List<SiteVendorTotalModel> _vendorTotals = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _vendorSearchController =
      TextEditingController();
  Timer? _searchDebounce;

  int _pageNumber = 1;
  bool _hasNext = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  double? _vendorTotalAmount;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _filtersApplied = false;

  @override
  void initState() {
    super.initState();
    final materialDataSource = MaterialRemoteDataSourceImpl(
      client: http.Client(),
    );
    _materialRepository = MaterialRepositoryImpl(
      remoteDataSource: materialDataSource,
    );

    final receiptDataSource = MaterialReceiptRemoteDataSourceImpl(
      client: http.Client(),
    );
    _receiptRepository = MaterialReceiptRepositoryImpl(
      remoteDataSource: receiptDataSource,
    );

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _vendorSearchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadVendorTotals();
    }
  }

  Future<void> _loadVendorTotals({bool refresh = false}) async {
    if (refresh) {
      _vendorTotals.clear();
      _pageNumber = 1;
      _hasNext = true;
      _errorMessage = null;
      _vendorTotalAmount = null;
      _isLoading = false;
      _isLoadingMore = false;
    }

    if (_isLoading || _isLoadingMore || !_hasNext) return;

    if (refresh) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    setState(() {});

    try {
      final searchText = _vendorSearchController.text.trim();
      final response = await _receiptRepository.getSiteVendorTotals(
        siteId: widget.site.siteID,
        materialId: _selectedMaterialId,
        searchText: searchText.isEmpty ? null : searchText,
        startDate: _startDate,
        endDate: _endDate,
        pageNumber: _pageNumber,
      );

      if (!mounted) return;
      setState(() {
        _vendorTotals.addAll(response.data);
        _hasNext = response.hasNext;
        _pageNumber = response.pageNumber + 1;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
        _vendorTotalAmount = response.vendorTotalAmount;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _onVendorSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _loadVendorTotals(refresh: true);
    });
  }

  int? _mapId(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value is num) return value.toInt();
      if (value is String && value.isNotEmpty) return int.tryParse(value);
    }
    return null;
  }

  String _mapName(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }

  Future<void> _pickMaterial() async {
    final material = await showSearchSelectionSheet<Map<String, dynamic>>(
      context,
      title: 'Select Material',
      loader: (q, page) async {
        final result = await _materialRepository.getMaterialListPage(
          searchText: q.isEmpty ? null : q,
          pageNumber: page,
        );
        if (page == 1 && q.isEmpty) {
          return (
            items: [
              const {'__all__': true, 'materialName': 'All'},
              ...result.items,
            ],
            hasNextPage: result.hasNextPage,
          );
        }
        return result;
      },
      labelBuilder: (m) => _mapName(m, ['materialName', 'MaterialName', 'name']),
      selectedLabel: _selectedMaterial,
    );
    if (material != null) {
      setState(() {
        if (material['__all__'] == true) {
          _selectedMaterial = 'All';
          _selectedMaterialId = null;
        } else {
          _selectedMaterial = _mapName(material, [
            'materialName',
            'MaterialName',
            'name',
          ]);
          _selectedMaterialId = _mapId(material, [
            'materialID',
            'MaterialID',
            'materialId',
            'id',
          ]);
        }
      });
      _loadVendorTotals(refresh: true);
    }
  }

  Widget _buildVendorCard(SiteVendorTotalModel vendor) {
    return GestureDetector(
      onTap: vendor.vendorID == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VendorMaterialsScreen(
                    site: widget.site,
                    vendorId: vendor.vendorID!,
                    vendorName: vendor.vendorName,
                    startDate: _startDate,
                    endDate: _endDate,
                    materialId: _selectedMaterialId,
                  ),
                ),
              );
            },
      child: Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              color: const Color(0xFFECE8E7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.business_outlined,
              color: Color(0xFF14110E),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vendor.vendorName,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF14110E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '₹${vendor.totalAmount.toStringAsFixed(2)}',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF10B981),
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

  String _formatDisplayDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_startDate ?? now)
          : (_endDate ?? _startDate ?? now),
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF14110E),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF14110E),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _applyFilters() {
    if (_startDate != null &&
        _endDate != null &&
        _endDate!.isBefore(_startDate!)) {
      showTopErrorBanner(
        context,
        'End date cannot be before start date',
      );
      return;
    }
    setState(() => _filtersApplied = true);
    _loadVendorTotals(refresh: true);
  }

  Widget _buildDateField({
    required String label,
    required DateTime? value,
    required bool isStart,
  }) {
    return GestureDetector(
      onTap: () => _pickDate(isStart: isStart),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F4F3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: Color(0xFF6B7280),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value != null ? _formatDisplayDate(value) : label,
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: value != null
                      ? const Color(0xFF14110E)
                      : const Color(0xFF9CA3AF),
                ),
              ),
            ),
            if (value != null)
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isStart) {
                      _startDate = null;
                    } else {
                      _endDate = null;
                    }
                  });
                },
                child: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFF6B7280),
                  size: 20,
                ),
              )
            else
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF6B7280),
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilterForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateField(
          label: 'Select Start Date',
          value: _startDate,
          isStart: true,
        ),
        const SizedBox(height: 12),
        _buildDateField(
          label: 'Select End Date',
          value: _endDate,
          isStart: false,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Apply',
              style: GoogleFonts.aBeeZee(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseBox() {
    final showSkeleton = _isLoading && _vendorTotalAmount == null;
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expense : $_selectedMaterial',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                if (showSkeleton)
                  _buildSkeletonBox(height: 22, width: 140)
                else
                  Text(
                    '₹${(_vendorTotalAmount ?? 0).toStringAsFixed(2)}',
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

  Widget _buildSkeletonBox({
    required double height,
    required double width,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(4),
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

  Widget _buildVendorCardSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F4F3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          _buildSkeletonBox(height: 40, width: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSkeletonBox(height: 14, width: 140),
                const SizedBox(height: 8),
                _buildSkeletonBox(height: 17, width: 110),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorListSkeleton() {
    return ListView(
      children: List.generate(6, (_) => _buildVendorCardSkeleton()),
    );
  }

  Widget _buildVendorList() {
    if (_isLoading && _vendorTotals.isEmpty) {
      return _buildVendorListSkeleton();
    }

    if (_errorMessage != null && _vendorTotals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _loadVendorTotals(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_vendorTotals.isEmpty) {
      return Center(
        child: Text(
          'No vendors found',
          style: GoogleFonts.aBeeZee(
            fontSize: 15,
            color: Colors.grey[600],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _vendorTotals.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _vendorTotals.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return _buildVendorCard(_vendorTotals[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE8E7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F4F3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Color(0xFF1F2937),
                        size: 20,
                      ),
                    ),
                  ),
                  if (_filtersApplied) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickMaterial,
                        child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F4F3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selectedMaterial,
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF14110E),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF6B7280),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (!_filtersApplied)
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: _buildDateFilterForm(),
                    ),
                  ),
                )
              else ...[
                if (_isLoading || _vendorTotalAmount != null) ...[
                  _buildExpenseBox(),
                  const SizedBox(height: 12),
                ],
                ClipRRect(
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
                            controller: _vendorSearchController,
                            onChanged: _onVendorSearchChanged,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: 'Search Vendors...',
                              hintStyle: const TextStyle(
                                color: Colors.black45,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: GoogleFonts.aBeeZee(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
                const SizedBox(height: 16),
                Expanded(child: _buildVendorList()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
