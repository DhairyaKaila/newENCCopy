import 'package:flutter/foundation.dart';
import '../data/models/material_receipt_detail_model.dart';
import '../domain/repositories/material_receipt_repository.dart';

class MaterialReceiptDetailProvider with ChangeNotifier {
  final MaterialReceiptRepository repository;

  MaterialReceiptDetailProvider({required this.repository});

  List<MaterialReceiptDetailModel> _receipts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MaterialReceiptDetailModel> get receipts => _receipts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAnalysisData({
    int? vendorID,
    required int siteId,
    int? materialID,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _receipts = await repository.getMaterialReceiptAnalysis(
        vendorID: vendorID,
        siteId: siteId,
        materialID: materialID,
        startDate: startDate,
        endDate: endDate,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
