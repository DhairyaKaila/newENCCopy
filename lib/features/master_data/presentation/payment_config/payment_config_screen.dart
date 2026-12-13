import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentConfigScreen extends StatefulWidget {
  const PaymentConfigScreen({super.key});

  @override
  State<PaymentConfigScreen> createState() => _PaymentConfigScreenState();
}

class _PaymentConfigScreenState extends State<PaymentConfigScreen> {
  bool _isPaymentConfigEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEFEEEA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Color(0xFF14110E),
              size: 20,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Payment Config',
          style: GoogleFonts.aBeeZee(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF14110E),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Main Configuration Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Icon and Title
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _isPaymentConfigEnabled 
                            ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                            : const Color(0xFFEFEEEA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _isPaymentConfigEnabled 
                            ? Icons.payment_outlined 
                            : Icons.money_off,
                        size: 40,
                        color: _isPaymentConfigEnabled 
                            ? const Color(0xFFFFD700) 
                            : const Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    Text(
                      'Payment Configuration',
                      style: GoogleFonts.aBeeZee(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF14110E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    Text(
                      _isPaymentConfigEnabled 
                          ? 'Payment configuration is enabled'
                          : 'Payment configuration is disabled',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.aBeeZee(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Modern Switch
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEEEA),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Enable Payment',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF14110E),
                            ),
                          ),
                          Switch(
                            value: _isPaymentConfigEnabled,
                            onChanged: (value) {
                              setState(() {
                                _isPaymentConfigEnabled = value;
                              });
                            },
                            activeColor: const Color(0xFFFFD700),
                            activeTrackColor: const Color(0xFFFFD700).withValues(alpha: 0.3),
                            inactiveThumbColor: const Color(0xFF757575),
                            inactiveTrackColor: const Color(0xFFE0E0E0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Payment Settings Card (shown when enabled)
            if (_isPaymentConfigEnabled) ...[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFFE0E0E0).withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.settings,
                              color: Color(0xFFFFD700),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Payment Settings',
                            style: GoogleFonts.aBeeZee(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF14110E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      _buildPaymentSettingRow('Default Payment Terms', 'Net 30 days', Icons.schedule),
                      _buildPaymentSettingRow('Currency', 'INR', Icons.currency_exchange),
                      _buildPaymentSettingRow('Tax Rate', '18%', Icons.percent),
                      _buildPaymentSettingRow('Late Fee', '2% per month', Icons.warning),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSettingRow(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFEFEEEA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: const Color(0xFF757575),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.aBeeZee(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
}
