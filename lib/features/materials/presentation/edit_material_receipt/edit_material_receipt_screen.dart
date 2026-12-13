import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';
import 'dart:async';
import 'dart:ui';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../home/domain/models/site_data.dart';
import '../../../sites/domain/repositories/material_receipt_repository.dart';
import '../../../sites/data/repositories/material_receipt_repository_impl.dart';
import '../../../sites/data/datasources/material_receipt_remote_data_source.dart';
import '../../../sites/domain/repositories/construction_site_repository.dart';
import '../../../sites/data/repositories/construction_site_repository_impl.dart';
import '../../../sites/data/datasources/construction_site_remote_data_source.dart';
import '../../../sites/data/models/material_receipt_detail_model.dart';
import '../../../sites/data/models/update_material_receipt_dto.dart';
import 'package:http/http.dart' as http;
import '../../../../app/constants/app_constants.dart';
import '../../../../app/widgets/top_success_banner.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/data/repositories/vendor_repository_impl.dart';
import '../../../vendors/data/datasources/vendor_remote_data_source.dart';
import '../../../materials/domain/repositories/material_repository.dart';
import '../../../materials/data/repositories/material_repository_impl.dart';
import '../../../materials/data/datasources/material_remote_data_source.dart';
import '../../../../core/services/cloudinary_service.dart';

class EditMaterialReceiptScreen extends StatefulWidget {
  const EditMaterialReceiptScreen({
    super.key,
    required this.receiptId,
    this.site,
  });

  final int receiptId;
  final SiteData? site;

  @override
  State<EditMaterialReceiptScreen> createState() =>
      _EditMaterialReceiptScreenState();
}

class _EditMaterialReceiptScreenState extends State<EditMaterialReceiptScreen> {
  // Form controllers
  final TextEditingController _receiptNumberController =
      TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _challanNumberController =
      TextEditingController();
  final TextEditingController _vehicleNoController = TextEditingController();
  final TextEditingController _receivedByController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  // Dropdown selections
  String? _selectedSite;
  String? _selectedVendor;
  String? _selectedMaterial;
  String? _selectedUnit;

  // Dates
  DateTime? _selectedReceiptDate;
  DateTime? _selectedChallanDate;

  // IDs (will be fetched from API in real implementation)
  int? _selectedVendorId;
  int? _selectedMaterialId;
  int? _selectedSiteId;
  int? _selectedUnitId;

  // Loading states
  bool _isLoading = false;
  bool _isLoadingData = false;
  bool _isUploadingImage = false;

  // Repositories
  late MaterialReceiptRepository _materialReceiptRepository;
  late VendorRepository _vendorRepository;
  late MaterialRepository _materialRepository;
  late ConstructionSiteRepository _constructionSiteRepository;

  // API data (lightweight lookup lists: id + name)
  List<Map<String, dynamic>> _sites = [];
  List<Map<String, dynamic>> _vendors = [];
  List<Map<String, dynamic>> _materials = [];
  List<Map<String, dynamic>> _units = [];

  // Challan photo selection
  bool _challanSelected = false;
  String? _uploadedPhotoPath;
  File? _selectedImageFile;
  final ImagePicker _imagePicker = ImagePicker();
  String? _existingChallanPhoto;

  // Calculate total amount
  double _calculateTotalAmount() {
    double quantity = double.tryParse(_quantityController.text) ?? 0;
    double rate = double.tryParse(_rateController.text) ?? 0;
    double gst = double.tryParse(_gstController.text) ?? 0;

    double subtotal = quantity * rate;
    double gstAmount = subtotal * (gst / 100);
    return subtotal + gstAmount;
  }

  @override
  void initState() {
    super.initState();
    _selectedSiteId = widget.site?.siteID;

    // Initialize repositories
    final materialReceiptRemoteDataSource = MaterialReceiptRemoteDataSourceImpl(
      client: http.Client(),
    );
    _materialReceiptRepository = MaterialReceiptRepositoryImpl(
      remoteDataSource: materialReceiptRemoteDataSource,
    );

    final vendorRemoteDataSource = VendorRemoteDataSourceImpl();
    _vendorRepository = VendorRepositoryImpl(vendorRemoteDataSource);

    final materialRemoteDataSource = MaterialRemoteDataSourceImpl(
      client: http.Client(),
    );
    _materialRepository = MaterialRepositoryImpl(
      remoteDataSource: materialRemoteDataSource,
    );

    final constructionSiteRemoteDataSource =
        ConstructionSiteRemoteDataSourceImpl();
    _constructionSiteRepository = ConstructionSiteRepositoryImpl(
      constructionSiteRemoteDataSource,
    );

    // Fetch data from APIs
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoadingData = true;
    });

    try {
      // Fetch dropdown data first
      await _fetchDropdownData();

      // Then fetch material receipt details and set dropdown selections
      await _fetchMaterialReceiptDetails();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to load data: $e',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } finally {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  Future<void> _fetchDropdownData() async {
    try {
      // Fetch all dropdown data in parallel (sites, vendors, materials, units)
      final results = await Future.wait([
        _constructionSiteRepository.getSimpleSites(),
        _vendorRepository.getVendorList(),
        _materialRepository.getMaterialList(),
        _materialRepository.getUnitList(),
      ]);

      final sites = results[0] as List<Map<String, dynamic>>;
      final vendors = results[1] as List<Map<String, dynamic>>;
      final materials = results[2] as List<Map<String, dynamic>>;
      final units = results[3] as List<Map<String, dynamic>>;

      setState(() {
        _sites = sites;
        _vendors = vendors;
        _materials = materials;
        _units = units;
      });

      // Set initial site if passed from widget
      if (widget.site != null && _sites.isNotEmpty) {
        final site = _sites.firstWhere(
          (s) => s['siteID'] == widget.site?.siteID,
          orElse: () => _sites[0],
        );
        _selectedSite = site['siteName'];
        _selectedSiteId = site['siteID'];
      }
    } catch (e) {}
  }

  Future<void> _fetchMaterialReceiptDetails() async {
    try {
      final receipt = await _materialReceiptRepository.getMaterialReceiptById(
        widget.receiptId,
        siteId: widget.site?.siteID,
      );

      setState(() {
        _receiptNumberController.text = receipt.receiptNumber;
        _selectedReceiptDate = receipt.receiptDate;
        _selectedVendorId = receipt.vendorID;
        _selectedMaterialId = receipt.materialID;
        _selectedSiteId = receipt.siteID;
        _receivedByController.text = receipt.receivedByPerson ?? '';

        _quantityController.text = receipt.quantity.toString();
        _rateController.text = receipt.rate.toString();
        _gstController.text = receipt.gst.toString();
        _challanNumberController.text = receipt.challanNumber;
        _vehicleNoController.text = receipt.vehicleNumber;
        _remarksController.text = receipt.remarks ?? '';

        _selectedChallanDate = receipt.challanDate;
        _existingChallanPhoto = receipt.challanPhoto;

        if (receipt.challanPhoto != null && receipt.challanPhoto!.isNotEmpty) {
          _challanSelected = true;
        }
      });

      // Set dropdown selections from receipt names (IDs already set above)
      if (receipt.vendorName != null && receipt.vendorName!.isNotEmpty) {
        _selectedVendor = receipt.vendorName;
      } else if (_vendors.isNotEmpty) {
        final match = _vendors.firstWhere(
          (v) =>
              _mapId(v, ['vendorID', 'VendorID', 'vendorId', 'id']) ==
              receipt.vendorID,
          orElse: () => _vendors[0],
        );
        _selectedVendor = _mapName(match, ['vendorName', 'VendorName', 'name']);
      }

      if (receipt.materialName != null && receipt.materialName!.isNotEmpty) {
        _selectedMaterial = receipt.materialName;
      } else if (_materials.isNotEmpty) {
        final match = _materials.firstWhere(
          (m) =>
              _mapId(m, ['materialID', 'MaterialID', 'materialId', 'id']) ==
              receipt.materialID,
          orElse: () => _materials[0],
        );
        _selectedMaterial = _mapName(match, [
          'materialName',
          'MaterialName',
          'name',
        ]);
      }

      // Unit: prefer receipt's unitID/unitName, else first available
      String? unitToSet;
      int? unitIdToSet;

      if (receipt.unitID != null) {
        unitIdToSet = receipt.unitID;
        final match = _units.where(
          (u) =>
              _mapId(u, ['unitID', 'UnitID', 'unitId', 'id']) == receipt.unitID,
        );
        if (match.isNotEmpty) {
          unitToSet = _mapName(match.first, ['unitName', 'UnitName', 'name']);
        } else if (receipt.unitName != null && receipt.unitName!.isNotEmpty) {
          unitToSet = receipt.unitName;
        } else if (_units.isNotEmpty) {
          unitToSet = _mapName(_units.first, ['unitName', 'UnitName', 'name']);
          unitIdToSet = _mapId(_units.first, [
            'unitID',
            'UnitID',
            'unitId',
            'id',
          ]);
        }
      } else if (receipt.unitName != null && receipt.unitName!.isNotEmpty) {
        unitToSet = receipt.unitName;
        final match = _units.where(
          (u) =>
              _mapName(u, ['unitName', 'UnitName', 'name']) == receipt.unitName,
        );
        if (match.isNotEmpty) {
          unitIdToSet = _mapId(match.first, [
            'unitID',
            'UnitID',
            'unitId',
            'id',
          ]);
        }
      } else if (_units.isNotEmpty) {
        unitToSet = _mapName(_units.first, ['unitName', 'UnitName', 'name']);
        unitIdToSet = _mapId(_units.first, [
          'unitID',
          'UnitID',
          'unitId',
          'id',
        ]);
      }

      if (unitToSet != null) {
        setState(() {
          _selectedUnit = unitToSet;
          _selectedUnitId = unitIdToSet;
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> _requestPermissions() async {
    try {
      final cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Camera permission is required to take photos',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
        return false;
      }

      final storageStatus = await Permission.photos.request();
      if (!storageStatus.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Photo library permission is required to select images',
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
        return false;
      }

      return true;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to request permissions',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      return false;
    }
  }

  Future<void> _pickImageFromCamera() async {
    if (!await _requestPermissions()) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImageFile = File(image.path);
          _challanSelected = true;
          _existingChallanPhoto =
              null; // Clear existing photo when new one is selected
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to capture photo',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _pickImageFromGallery() async {
    if (!await _requestPermissions()) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImageFile = File(image.path);
          _challanSelected = true;
          _existingChallanPhoto =
              null; // Clear existing photo when new one is selected
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to select image',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
  }

  void _showPhotoSelectionBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Photo',
              style: GoogleFonts.aBeeZee(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF3B82F6)),
              title: Text(
                'Take Photo',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1F2937),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Color(0xFF3B82F6),
              ),
              title: Text(
                'Choose from Gallery',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1F2937),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.aBeeZee(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _removeImage() {
    setState(() {
      _selectedImageFile = null;
      _challanSelected = false;
      _uploadedPhotoPath = null;
      _existingChallanPhoto = null;
    });
  }

  Future<String> _uploadImage() async {
    if (_selectedImageFile == null) return '';

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final imageUrl = await CloudinaryService.uploadImage(_selectedImageFile!);
      return imageUrl ?? '';
    } finally {
      setState(() {
        _isUploadingImage = false;
      });
    }
  }

  @override
  void dispose() {
    _receiptNumberController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _gstController.dispose();
    _challanNumberController.dispose();
    _vehicleNoController.dispose();
    _receivedByController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<T?> _showSearchSheet<T>({
    required String title,
    required Future<({List<T> items, bool hasNextPage})> Function(
      String query,
      int pageNumber,
    )
    loader,
    required String Function(T) labelBuilder,
    String? selectedLabel,
  }) async {
    final searchController = TextEditingController();
    final scrollController = ScrollController();
    Timer? debounce;

    final result = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        List<T> items = <T>[];
        bool isLoading = true;
        bool hasLoaded = false;
        bool fetchStarted = false;
        bool isLoadingMore = false;
        bool hasNextPage = true;
        int pageNumber = 1;
        String? loadError;
        String query = '';

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final mediaQuery = MediaQuery.of(context);
            final sheetHeight = mediaQuery.size.height * 0.7;

            late void Function() maybeAutoLoadMore;

            Future<void> fetch(String q) async {
              if (!sheetContext.mounted) return;
              try {
                final result = await loader(q, 1);
                if (!sheetContext.mounted) return;
                setSheetState(() {
                  items = List<T>.from(result.items);
                  hasNextPage = result.hasNextPage;
                  pageNumber = 1;
                  isLoading = false;
                  hasLoaded = true;
                  loadError = null;
                });
                maybeAutoLoadMore();
              } catch (e) {
                if (!sheetContext.mounted) return;
                setSheetState(() {
                  isLoading = false;
                  hasLoaded = true;
                  loadError = 'Failed to load. Please try again.';
                });
              }
            }

            Future<void> loadMore() async {
              if (isLoadingMore || !hasNextPage || isLoading) return;
              setSheetState(() => isLoadingMore = true);
              try {
                final result = await loader(query, pageNumber + 1);
                if (!sheetContext.mounted) return;
                setSheetState(() {
                  items = [...items, ...result.items];
                  hasNextPage = result.hasNextPage;
                  pageNumber += 1;
                  isLoadingMore = false;
                });
                maybeAutoLoadMore();
              } catch (_) {
                if (!sheetContext.mounted) return;
                setSheetState(() => isLoadingMore = false);
              }
            }

            maybeAutoLoadMore = () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!sheetContext.mounted) return;
                if (hasNextPage &&
                    !isLoadingMore &&
                    !isLoading &&
                    scrollController.hasClients &&
                    scrollController.position.maxScrollExtent <= 0) {
                  loadMore();
                }
              });
            };

            if (!fetchStarted) {
              fetchStarted = true;
              WidgetsBinding.instance.addPostFrameCallback((_) => fetch(''));
            }

            return SizedBox(
              height: sheetHeight < 200 ? 200 : sheetHeight,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.aBeeZee(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: searchController,
                      onChanged: (v) {
                        query = v;
                        debounce?.cancel();
                        debounce = Timer(const Duration(milliseconds: 400), () {
                          if (!sheetContext.mounted) return;
                          setSheetState(() => isLoading = true);
                          fetch(query);
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: GoogleFonts.aBeeZee(
                          fontSize: 14,
                          color: const Color(0xFF9CA3AF),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF3F4F6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                      style: GoogleFonts.aBeeZee(fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: isLoading && !hasLoaded
                        ? const Center(child: CircularProgressIndicator())
                        : loadError != null
                        ? Center(
                            child: Text(
                              loadError!,
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          )
                        : items.isEmpty
                        ? Center(
                            child: Text(
                              'No results found',
                              style: GoogleFonts.aBeeZee(
                                fontSize: 14,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          )
                        : NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.pixels >=
                                  notification.metrics.maxScrollExtent - 200) {
                                loadMore();
                              }
                              return false;
                            },
                            child: ListView.separated(
                              controller: scrollController,
                              itemCount: items.length + (isLoadingMore ? 1 : 0),
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                if (index >= items.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                final item = items[index];
                                final label = labelBuilder(item);
                                return ListTile(
                                  title: Text(
                                    label,
                                    style: GoogleFonts.aBeeZee(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF1F2937),
                                    ),
                                  ),
                                  trailing: label == selectedLabel
                                      ? const Icon(
                                          Icons.check,
                                          color: Color(0xFF3B82F6),
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () =>
                                      Navigator.pop(sheetContext, item),
                                );
                              },
                            ),
                          ),
                  ),
                  if (isLoading && hasLoaded)
                    const LinearProgressIndicator(minHeight: 2),
                ],
              ),
            );
          },
        );
      },
    );

    debounce?.cancel();
    // Dispose after the sheet's dismiss animation finishes to avoid
    // "TextEditingController was used after being disposed" errors.
    Future.delayed(const Duration(milliseconds: 500), () {
      searchController.dispose();
      scrollController.dispose();
    });
    return result;
  }

  Widget _buildPickerField(String label, String? value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.aBeeZee(
                      fontSize: 14,
                      color: const Color(0xFF374151),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value ?? 'Select $label',
                    style: GoogleFonts.aBeeZee(
                      fontSize: 14,
                      color: value != null
                          ? const Color(0xFF1F2937)
                          : const Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF9CA3AF),
              size: 20,
            ),
          ],
        ),
      ),
    );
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
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }
    return '';
  }

  Future<void> _pickVendor() async {
    final vendor = await _showSearchSheet<Map<String, dynamic>>(
      title: 'Select Vendor',
      loader: (q, page) => _vendorRepository.getVendorListPage(
        searchText: q.isEmpty ? null : q,
        pageNumber: page,
      ),
      labelBuilder: (v) => _mapName(v, ['vendorName', 'VendorName', 'name']),
      selectedLabel: _selectedVendor,
    );
    if (vendor != null) {
      setState(() {
        _selectedVendor = _mapName(vendor, [
          'vendorName',
          'VendorName',
          'name',
        ]);
        _selectedVendorId = _mapId(vendor, [
          'vendorID',
          'VendorID',
          'vendorId',
          'id',
        ]);
      });
    }
  }

  Future<void> _pickMaterial() async {
    final material = await _showSearchSheet<Map<String, dynamic>>(
      title: 'Select Material',
      loader: (q, page) => _materialRepository.getMaterialListPage(
        searchText: q.isEmpty ? null : q,
        pageNumber: page,
      ),
      labelBuilder: (m) =>
          _mapName(m, ['materialName', 'MaterialName', 'name']),
      selectedLabel: _selectedMaterial,
    );
    if (material != null) {
      setState(() {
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
      });
    }
  }

  Future<void> _pickUnit() async {
    final unit = await _showSearchSheet<Map<String, dynamic>>(
      title: 'Select Unit',
      loader: (q, page) => _materialRepository.getUnitListPage(
        searchText: q.isEmpty ? null : q,
        pageNumber: page,
      ),
      labelBuilder: (u) => _mapName(u, ['unitName', 'UnitName', 'name']),
      selectedLabel: _selectedUnit,
    );
    if (unit != null) {
      setState(() {
        _selectedUnit = _mapName(unit, ['unitName', 'UnitName', 'name']);
        _selectedUnitId = _mapId(unit, ['unitID', 'UnitID', 'unitId', 'id']);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            child: const Icon(
              Icons.arrow_back_ios_rounded,
              color: Color(0xFF1F2937),
              size: 20,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Material Receipt',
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
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Site Info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF3B82F6,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFF3B82F6),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.site?.name ?? 'Select Site',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                Text(
                                  'Current site',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 12,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Form Fields
                    _buildTextField(
                      'Receipt Number',
                      _receiptNumberController,
                      TextInputType.text,
                      true,
                      null,
                    ),
                    const SizedBox(height: 16),

                    _buildDateField('Receipt Date', _selectedReceiptDate, (
                      date,
                    ) {
                      setState(() {
                        _selectedReceiptDate = date;
                      });
                    }),
                    const SizedBox(height: 16),

                    _buildPickerField(
                      'Vendor Name',
                      _selectedVendor,
                      _pickVendor,
                    ),
                    const SizedBox(height: 16),

                    _buildPickerField(
                      'Material Name',
                      _selectedMaterial,
                      _pickMaterial,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            'Quantity',
                            _quantityController,
                            TextInputType.number,
                            false,
                            (value) {
                              setState(() {}); // Recalculate total
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildPickerField(
                            'Unit',
                            _selectedUnit,
                            _pickUnit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'Rate (₹)',
                      _rateController,
                      TextInputType.number,
                      false,
                      (value) {
                        setState(() {}); // Recalculate total
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'GST%',
                      _gstController,
                      TextInputType.number,
                      false,
                      (value) {
                        setState(() {}); // Recalculate total
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildReadOnlyField(
                      'Total Amount',
                      '₹${_calculateTotalAmount().toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'Vehicle No',
                      _vehicleNoController,
                      TextInputType.text,
                      true,
                      null,
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'Received By',
                      _receivedByController,
                      TextInputType.text,
                      true,
                      null,
                    ),
                    const SizedBox(height: 16),

                    // Challan Photo
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _challanSelected
                              ? const Color(0xFF3B82F6)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.photo_camera_outlined,
                            color: _challanSelected
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Challan Photo',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                                Text(
                                  _challanSelected
                                      ? 'Selected'
                                      : 'Not Selected',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 12,
                                    color: _challanSelected
                                        ? const Color(0xFF3B82F6)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: _showPhotoSelectionBottomSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _challanSelected
                                    ? const Color(0xFF3B82F6)
                                    : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _challanSelected
                                    ? 'Change Photo'
                                    : 'Select Photo',
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _challanSelected
                                      ? Colors.white
                                      : const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Image Preview (existing or new)
                    if (_existingChallanPhoto != null &&
                        _existingChallanPhoto!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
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
                                  'Existing Challan Photo',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                IconButton(
                                  onPressed: _showPhotoSelectionBottomSheet,
                                  icon: const Icon(
                                    Icons.refresh,
                                    color: Color(0xFF3B82F6),
                                    size: 20,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _existingChallanPhoto!.startsWith('http')
                                    ? _existingChallanPhoto!
                                    : '${AppConstants.apiBaseUrl}/${_existingChallanPhoto}',
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 200,
                                    width: double.infinity,
                                    color: Colors.grey[200],
                                    child: Center(
                                      child: Text(
                                        'Failed to load image',
                                        style: GoogleFonts.aBeeZee(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_selectedImageFile != null)
                      Container(
                        padding: const EdgeInsets.all(12),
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
                                  'New Challan Photo',
                                  style: GoogleFonts.aBeeZee(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: _removeImage,
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: _showPhotoSelectionBottomSheet,
                                      icon: const Icon(
                                        Icons.refresh,
                                        color: Color(0xFF3B82F6),
                                        size: 20,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedImageFile!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'Remarks',
                      _remarksController,
                      TextInputType.multiline,
                      false,
                      null,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      'Challan Number',
                      _challanNumberController,
                      TextInputType.text,
                      false,
                      null,
                    ),
                    const SizedBox(height: 16),

                    _buildDateField('Challan Date', _selectedChallanDate, (
                      date,
                    ) {
                      setState(() {
                        _selectedChallanDate = date;
                      });
                    }),
                    const SizedBox(height: 16),

                    const SizedBox(height: 32),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                            _canSubmit() && !_isLoading && !_isUploadingImage
                            ? _submitForm
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _canSubmit() && !_isLoading && !_isUploadingImage
                              ? const Color(0xFF3B82F6)
                              : const Color(0xFFE5E7EB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading || _isUploadingImage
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
                                'Update Material Receipt',
                                style: GoogleFonts.aBeeZee(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _canSubmit()
                                      ? Colors.white
                                      : const Color(0xFF9CA3AF),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoadingData)
                Container(
                  color: Colors.white.withValues(alpha: 0.8),
                  child: Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF3B82F6),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Loading data...',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(
          'Select $label',
          style: GoogleFonts.aBeeZee(
            fontSize: 14,
            color: const Color(0xFF9CA3AF),
            fontWeight: FontWeight.w400,
          ),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: GoogleFonts.aBeeZee(
                fontSize: 14,
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.aBeeZee(
            fontSize: 14,
            color: const Color(0xFF374151),
            fontWeight: FontWeight.w500,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF9CA3AF),
            size: 20,
          ),
        ),
        style: GoogleFonts.aBeeZee(
          fontSize: 14,
          color: const Color(0xFF1F2937),
          fontWeight: FontWeight.w500,
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(8),
        elevation: 2,
        isExpanded: true,
        menuMaxHeight: 250,
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    TextInputType keyboardType,
    bool required,
    Function(String?)? onChanged, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label + (required ? ' *' : ''),
          labelStyle: GoogleFonts.aBeeZee(
            fontSize: 14,
            color: const Color(0xFF374151),
            fontWeight: FontWeight.w500,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          hintStyle: GoogleFonts.aBeeZee(
            fontSize: 14,
            color: const Color(0xFF9CA3AF),
            fontWeight: FontWeight.w400,
          ),
        ),
        style: GoogleFonts.aBeeZee(
          fontSize: 14,
          color: const Color(0xFF1F2937),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF374151),
                  ),
                ),
                Text(
                  'Auto-calculated',
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.aBeeZee(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(
    String label,
    DateTime? selectedDate,
    Function(DateTime?) onChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            builder: (context, child) {
              return Theme(
                data: ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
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
            onChanged(picked);
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        color: const Color(0xFF374151),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedDate != null
                          ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                          : 'Select date',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        color: selectedDate != null
                            ? const Color(0xFF1F2937)
                            : const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.calendar_today,
                color: Color(0xFF9CA3AF),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canSubmit() {
    final quantity = double.tryParse(_quantityController.text.trim());
    final rate = double.tryParse(_rateController.text.trim());
    final gst = double.tryParse(_gstController.text.trim());

    return _selectedSiteId != null &&
        _selectedVendorId != null &&
        _selectedMaterialId != null &&
        _selectedVendor != null &&
        _selectedMaterial != null &&
        _selectedUnit != null &&
        _receiptNumberController.text.trim().isNotEmpty &&
        _selectedReceiptDate != null &&
        _quantityController.text.trim().isNotEmpty &&
        _rateController.text.trim().isNotEmpty &&
        _vehicleNoController.text.trim().isNotEmpty &&
        _receivedByController.text.trim().isNotEmpty &&
        _challanNumberController.text.trim().isNotEmpty &&
        _selectedChallanDate != null &&
        quantity != null &&
        quantity > 0 &&
        rate != null &&
        rate > 0 &&
        gst != null;
  }

  Future<void> _submitForm() async {
    if (!_canSubmit()) {
      String errorMessage = 'Please fill all required fields';
      if (_selectedVendorId == null) {
        errorMessage = 'Please select vendor';
      } else if (_selectedMaterialId == null) {
        errorMessage = 'Please select material';
      } else if (_selectedUnit == null) {
        errorMessage = 'Please select unit';
      } else if (_quantityController.text.isEmpty) {
        errorMessage = 'Please enter quantity';
      } else if (_rateController.text.isEmpty) {
        errorMessage = 'Please enter rate';
      } else if (_vehicleNoController.text.isEmpty) {
        errorMessage = 'Please enter vehicle number';
      } else if (_challanNumberController.text.isEmpty) {
        errorMessage = 'Please enter challan number';
      } else if (_selectedChallanDate == null) {
        errorMessage = 'Please select challan date';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            errorMessage,
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      return;
    }

    final gstValue = double.tryParse(_gstController.text.trim()) ?? 0;
    if (gstValue < 0 || gstValue > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'GST must be between 0 and 100',
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Upload image if new one selected
      String filePath = _existingChallanPhoto ?? '';
      if (_selectedImageFile != null) {
        try {
          filePath = await _uploadImage();
          if (filePath.isEmpty) {
            throw Exception('Failed to upload image');
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                'Failed to upload image: $e',
                style: GoogleFonts.aBeeZee(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      // Calculate values
      final quantity = double.tryParse(_quantityController.text.trim()) ?? 0;
      final rate = double.tryParse(_rateController.text.trim()) ?? 0;
      final gst = double.tryParse(_gstController.text.trim()) ?? 0;

      // Create update DTO (new API contract)
      final updateDto = UpdateMaterialReceiptDto(
        receiptNumber: _receiptNumberController.text.trim(),
        receiptDate: _selectedReceiptDate!,
        siteID: _selectedSiteId!,
        vendorID: _selectedVendorId!,
        materialID: _selectedMaterialId!,
        unitID: _selectedUnitId,
        quantity: quantity,
        rate: rate,
        gst: gst,
        challanNumber: _challanNumberController.text.trim(),
        challanDate: _selectedChallanDate!,
        vehicleNumber: _vehicleNoController.text.trim(),
        receivedByPerson: _receivedByController.text.trim(),
        remarks: _remarksController.text.trim().isEmpty
            ? null
            : _remarksController.text.trim(),
        challanPhoto: filePath.isEmpty ? null : filePath,
        isApproved: false,
      );

      // Call API
      await _materialReceiptRepository.updateMaterialReceipt(
        widget.receiptId,
        updateDto,
      );

      // Show success message at top
      showTopSuccessBanner(context, 'Material Receipt Updated Successfully');

      // Navigate back with success result
      Navigator.pop(context, true);
    } catch (e) {
      // Show error message
      String errorMessage = 'Failed to update material receipt';
      if (e.toString().contains('timeout')) {
        errorMessage = 'Connection timeout. Server not responding.';
      } else if (e.toString().contains('Unauthorized')) {
        errorMessage = 'Unauthorized. Please login again.';
      } else if (e.toString().contains('Access denied')) {
        errorMessage =
            'Access denied. You do not have permission to update material receipts.';
      } else if (e.toString().contains('Server error')) {
        errorMessage = 'Server error. Please try again later.';
      } else if (e.toString().contains('Bad request')) {
        errorMessage = 'Bad request. Please check your input.';
      } else if (e.toString().contains('not found')) {
        errorMessage = 'Material receipt not found.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            errorMessage,
            style: GoogleFonts.aBeeZee(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
