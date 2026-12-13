import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app/constants/app_constants.dart';

class PdfService {
  /// Generate Material Receipt PDF
  Future<String?> generateMaterialReceiptPdf({
    required Map<String, dynamic> receipt,
    required String baseUrl,
  }) async {

    try {
      // Load app logo
      final appLogoImage = await _loadAppLogo();

      // Download challan image if available
      pw.MemoryImage? challanImage;
      final challanPhoto = receipt['challanPhoto'] ?? receipt['ChallanPhoto'];
      
      if (challanPhoto != null && challanPhoto.toString().isNotEmpty) {
        try {
          final imageUrl = challanPhoto.toString().startsWith('http')
              ? challanPhoto.toString()
              : '$baseUrl${challanPhoto.toString()}';
              
          final response = await http.get(Uri.parse(imageUrl));
          if (response.statusCode == 200) {
            challanImage = pw.MemoryImage(response.bodyBytes);
          }
        } catch (e) {
        }
      }

      // Create PDF document
      final pdf = pw.Document();

      // Build PDF
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(48),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Company Header
                _buildCompanyHeader(appLogoImage),
                
                pw.SizedBox(height: 24),
                
                // Title
                pw.Center(
                  child: pw.Text(
                    'MATERIAL RECEIPT',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                ),
                
                pw.SizedBox(height: 24),
                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 24),
                
                // Receipt Information
                _buildSectionTitle('Receipt Information'),
                pw.SizedBox(height: 12),
                _buildReceiptInfo(receipt),
                
                pw.SizedBox(height: 24),
                
                // Material Details
                _buildSectionTitle('Material Details'),
                pw.SizedBox(height: 12),
                _buildMaterialDetails(receipt),
                
                pw.SizedBox(height: 24),
                
                // Challan Details
                _buildSectionTitle('Challan Details'),
                pw.SizedBox(height: 12),
                _buildChallanDetails(receipt),
                
                pw.SizedBox(height: 24),
                
                // Remarks
                _buildSectionTitle('Remarks'),
                pw.SizedBox(height: 12),
                pw.Text(
                  _getRemarks(receipt),
                  style: pw.TextStyle(fontSize: 12),
                ),
                
                pw.SizedBox(height: 32),
                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 16),
                
                // Footer
                _buildFooter(),
              ],
            );
          },
        ),
      );

      // Save PDF
      final filePath = await savePdf(
        pdf,
        receipt['receiptNumber'] ?? receipt['ReceiptNumber'] ?? 'REC001',
      );
      
      if (filePath != null) {
        final file = File(filePath);
      }
      
      return filePath;
    } catch (e) {
      return null;
    }
  }

  pw.Widget _buildCompanyHeader(pw.MemoryImage? appLogoImage) {
    return pw.Row(
      children: [
        pw.ClipRRect(
          horizontalRadius: 8,
          verticalRadius: 8,
          child: pw.Container(
            width: 60,
            height: 60,
            decoration: pw.BoxDecoration(
              color: PdfColors.grey300,
            ),
            child: appLogoImage != null
                ? pw.Image(appLogoImage, fit: pw.BoxFit.cover)
                : pw.Center(
                    child: pw.Text(
                      'LOGO',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ),
          ),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'ENC',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.black,
                ),
              ),
              pw.Text(
                'construction management',
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<pw.MemoryImage?> _loadAppLogo() async {
    try {
      final logoData = await rootBundle.load('assets/images/app_logo.jpg');
      final logoBytes = logoData.buffer.asUint8List();
      return pw.MemoryImage(logoBytes);
    } catch (e) {
      return null;
    }
  }

  pw.Widget _buildSectionTitle(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 14,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.black,
        decoration: pw.TextDecoration.underline,
      ),
    );
  }

  pw.Widget _buildReceiptInfo(Map<String, dynamic> receipt) {
    return pw.Table(
      columnWidths: {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
      },
      children: [
        _buildTableRow('Receipt Number', receipt['receiptNumber'] ?? receipt['ReceiptNumber'] ?? 'N/A'),
        _buildTableRow('Receipt Date', _formatDate(receipt['receiptDate'])),
        _buildTableRow('Site Name', receipt['siteName'] ?? 'N/A'),
        _buildTableRow('Vendor Name', receipt['vendorName'] ?? receipt['Vendor name'] ?? 'N/A'),
        _buildTableRow('Material Name', receipt['materialName'] ?? receipt['Material name'] ?? 'N/A'),
      ],
    );
  }

  pw.Widget _buildMaterialDetails(Map<String, dynamic> receipt) {
    return pw.Table(
      columnWidths: {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
      },
      children: [
        _buildTableRow('Quantity', '${receipt['quantity'] ?? receipt['Quantity'] ?? '0'} ${receipt['unit'] ?? receipt['Unit'] ?? ''}'),
        _buildTableRow('Rate', _formatCurrency(receipt['rate'] ?? receipt['Rate'] ?? '0')),
        _buildTableRow('GST %', receipt['gst'] ?? receipt['GST'] ?? '0%'),
        _buildTableRow('Amount', _formatCurrency(receipt['amount'] ?? receipt['Amount'] ?? '0')),
      ],
    );
  }

  String _getRemarks(Map<String, dynamic> receipt) {
    final remarks = receipt['remarks'] ?? receipt['Remarks'];
    if (remarks == null || remarks.toString().trim().isEmpty) {
      return 'No remarks';
    }
    return remarks.toString();
  }

  pw.Widget _buildChallanDetails(Map<String, dynamic> receipt) {
    return pw.Table(
      columnWidths: {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
      },
      children: [
        _buildTableRow('Challan Number', receipt['challanNumber'] ?? 'N/A'),
        _buildTableRow('Challan Date', _formatDate(receipt['challanDate'])),
        _buildTableRow('Vehicle Number', receipt['vehicleNo'] ?? receipt['VehicleNo'] ?? 'N/A'),
      ],
    );
  }

  pw.Widget _buildAuditInfo(Map<String, dynamic> receipt) {
    return pw.Table(
      columnWidths: {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
      },
      children: [
        _buildTableRow('Created Date', _formatDate(receipt['createdAt'] ?? receipt['created at'])),
        _buildTableRow('Modified Date', _formatDate(receipt['modifiedDate'])),
      ],
    );
  }

  pw.TableRow _buildTableRow(String label, dynamic value) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Text(
            value?.toString() ?? 'N/A',
            style: pw.TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Center(
          child: pw.Text(
            'Generated By ENC App',
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'Generated On: ${DateTime.now().toString()}',
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
        ),
      ],
    );
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '0.00';
    String strValue = value.toString();
    if (strValue.startsWith('Rs.')) return strValue.replaceFirst('Rs.', '');
    if (strValue.startsWith('Rs')) return strValue.replaceFirst('Rs', '');
    if (strValue.startsWith('₹')) return strValue.replaceFirst('₹', '');
    return strValue;
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is DateTime) {
      return '${date.day}/${date.month}/${date.year}';
    }
    if (date is String) {
      try {
        final parsedDate = DateTime.parse(date);
        return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
      } catch (e) {
        return date;
      }
    }
    return 'N/A';
  }

  /// Save PDF to device storage
  Future<String?> savePdf(pw.Document pdf, String receiptNumber) async {
    try {
      // Request storage permission
      final status = await _requestStoragePermission();
      if (!status) {
        return null;
      }

      // Get downloads directory
      final directory = await getDownloadsDirectory();
      if (directory == null) {
        return null;
      }

      // Create ENC folder if it doesn't exist
      final encDirectory = Directory('${directory.path}/ENC');
      if (!await encDirectory.exists()) {
        await encDirectory.create(recursive: true);
      }

      // Generate file name
      final fileName = 'MaterialReceipt_${receiptNumber.replaceAll(' ', '_')}.pdf';
      final filePath = '${encDirectory.path}/$fileName';

      // Save PDF
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());
      
      return filePath;
    } catch (e) {
      return null;
    }
  }

  /// Request storage permission
  Future<bool> _requestStoragePermission() async {
    try {
      // For Android 13+ (API 33+), use media permissions
      // For older versions, use storage permission
      if (Platform.isAndroid) {
        final androidInfo = await _getAndroidVersion();
        if (androidInfo >= 33) {
          // Android 13+ - request media permissions
          final status = await Permission.photos.request();
          if (status.isGranted) return true;
          
          // Fallback to manage external storage
          final manageStatus = await Permission.manageExternalStorage.request();
          return manageStatus.isGranted;
        } else {
          // Android < 13 - request storage permission
          final status = await Permission.storage.request();
          if (status.isGranted) return true;
          
          // Fallback to manage external storage
          final manageStatus = await Permission.manageExternalStorage.request();
          return manageStatus.isGranted;
        }
      }
      return true; // iOS doesn't need explicit storage permission for app directory
    } catch (e) {
      return false;
    }
  }

  Future<int> _getAndroidVersion() async {
    // Default to 33 (Android 13) if we can't determine version
    return 33;
  }

  /// Open PDF file
  Future<void> openPdf(String filePath) async {
    try {
      
      // Check if file exists
      final file = File(filePath);
      if (!await file.exists()) {
        return;
      }
      
      // Use open_file to open the PDF with default viewer
      final result = await OpenFile.open(
        filePath,
        type: 'application/pdf',
      );
      
      
      if (result.type == ResultType.error) {
      } else if (result.type == ResultType.noAppToOpen) {
      }
    } catch (e) {
    }
  }

  /// Share PDF file
  Future<void> sharePdf(String filePath) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Material Receipt PDF',
        text: 'Please find attached the Material Receipt PDF.',
      );
    } catch (e) {
    }
  }
}
