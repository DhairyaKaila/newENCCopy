import '../../data/models/material_receipt_model.dart';
import '../../data/models/paginated_material_receipt_response.dart';
import '../../data/models/material_receipt_detail_model.dart';
import '../../data/models/update_material_receipt_dto.dart';
import '../../data/models/site_vendor_total_model.dart';
import '../../data/models/vendor_material_total_model.dart';

abstract class MaterialReceiptRepository {
  Future<PaginatedMaterialReceiptResponse> getMaterialReceipts({
    required int pageNumber,
    required int pageSize,
    int? siteID,
    String? vendorName,
    String? materialName,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<PaginatedMaterialReceiptResponse> searchMaterialReceipts({
    required String keyword,
    required int pageNumber,
    required int pageSize,
    int? siteId,
  });

  Future<void> createMaterialReceipt(Map<String, dynamic> receiptData);

  Future<void> deleteMaterialReceipt(int id, {int? siteId});

  Future<MaterialReceiptDetailModel> getMaterialReceiptById(int id, {int? siteId});

  Future<void> updateMaterialReceipt(int id, UpdateMaterialReceiptDto dto);

  Future<List<MaterialReceiptDetailModel>> getMaterialReceiptAnalysis({
    int? vendorID,
    required int siteId,
    int? materialID,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<double> getSiteTotalAmount({required int siteId});

  Future<PaginatedSiteVendorTotalResponse> getSiteVendorTotals({
    required int siteId,
    int? materialId,
    String? searchText,
    DateTime? startDate,
    DateTime? endDate,
    required int pageNumber,
  });

  Future<VendorMaterialTotalsResponse> getVendorMaterialTotals({
    required int vendorId,
    required int siteId,
    DateTime? startDate,
    DateTime? endDate,
    int? materialId,
  });
}
