import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';

class PdfService {
  static Future<Uint8List> generateRechargeReport(
    List<MobileNumberModel> mobileNumbers,
    List<RechargeModel> recharges,
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoExtraLight();
    final boldFont = await PdfGoogleFonts.nunitoExtraBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(font, boldFont, 'Full Recharge Report'),
          pw.SizedBox(height: 20),
          _buildSummary(font, boldFont, mobileNumbers, recharges),
          pw.SizedBox(height: 20),
          _buildRechargeTable(font, boldFont, recharges, mobileNumbers),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> generateMobileWiseReport(
    MobileNumberModel mobile,
    List<RechargeModel> recharges,
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoExtraLight();
    final boldFont = await PdfGoogleFonts.nunitoExtraBold();

    final mobileRecharges =
        recharges.where((r) => r.mobileId == mobile.id).toList()
          ..sort((a, b) => b.rechargeDate.compareTo(a.rechargeDate));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(font, boldFont, 'Mobile Recharge Report'),
          pw.SizedBox(height: 20),
          _buildMobileInfo(font, boldFont, mobile, mobileRecharges),
          pw.SizedBox(height: 20),
          _buildRechargeTable(font, boldFont, mobileRecharges, [mobile]),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> generateMonthlyStatement(
    int month,
    int year,
    List<MobileNumberModel> mobileNumbers,
    List<RechargeModel> recharges,
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.nunitoExtraLight();
    final boldFont = await PdfGoogleFonts.nunitoExtraBold();

    final monthlyRecharges = recharges.where((r) {
      return r.rechargeDate.month == month && r.rechargeDate.year == year;
    }).toList()..sort((a, b) => b.rechargeDate.compareTo(a.rechargeDate));

    final monthName = DateFormat('MMMM yyyy').format(DateTime(year, month));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(font, boldFont, 'Monthly Statement - $monthName'),
          pw.SizedBox(height: 20),
          _buildSummary(font, boldFont, mobileNumbers, monthlyRecharges),
          pw.SizedBox(height: 20),
          _buildRechargeTable(font, boldFont, monthlyRecharges, mobileNumbers),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(pw.Font font, pw.Font boldFont, String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'NextRecharge',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 24,
            color: PdfColors.blue800,
          ),
        ),
        pw.Text(title, style: pw.TextStyle(font: font, fontSize: 18)),
        pw.Text(
          'Generated on: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
          style: pw.TextStyle(
            font: font,
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
        pw.Divider(),
      ],
    );
  }

  static pw.Widget _buildSummary(
    pw.Font font,
    pw.Font boldFont,
    List<MobileNumberModel> mobiles,
    List<RechargeModel> recharges,
  ) {
    double total = 0;
    for (var r in recharges) {
      total += r.amount;
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Summary', style: pw.TextStyle(font: boldFont, fontSize: 14)),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Recharges:', style: pw.TextStyle(font: font)),
              pw.Text(
                '${recharges.length}',
                style: pw.TextStyle(font: boldFont),
              ),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Amount:', style: pw.TextStyle(font: font)),
              pw.Text(
                'INR ${total.toStringAsFixed(2)}',
                style: pw.TextStyle(font: boldFont, color: PdfColors.blue800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMobileInfo(
    pw.Font font,
    pw.Font boldFont,
    MobileNumberModel mobile,
    List<RechargeModel> recharges,
  ) {
    double total = 0;
    for (var r in recharges) {
      total += r.amount;
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            mobile.name,
            style: pw.TextStyle(font: boldFont, fontSize: 16),
          ),
          pw.Text(
            '${mobile.number} (${mobile.operator})',
            style: pw.TextStyle(
              font: font,
              fontSize: 12,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Spent:', style: pw.TextStyle(font: font)),
              pw.Text(
                'INR ${total.toStringAsFixed(2)}',
                style: pw.TextStyle(font: boldFont, color: PdfColors.blue800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRechargeTable(
    pw.Font font,
    pw.Font boldFont,
    List<RechargeModel> recharges,
    List<MobileNumberModel> mobiles,
  ) {
    return pw.Table.fromTextArray(
      headers: ['Date', 'Mobile', 'Plan', 'Validity', 'Expiry', 'Amount'],
      data: recharges.map((r) {
        final mobile = mobiles.firstWhere(
          (m) => m.id == r.mobileId,
          orElse: () => MobileNumberModel(
            name: 'Unknown',
            number: '',
            operator: '',
            isFamily: false,
            relationship: 'Unknown',
          ),
        );
        return [
          DateFormat('dd MMM yyyy').format(r.rechargeDate),
          mobile.name,
          r.planName,
          '${r.validityDays} days',
          DateFormat('dd MMM yyyy').format(r.expiryDate),
          'INR ${r.amount.toStringAsFixed(0)}',
        ];
      }).toList(),
      headerStyle: pw.TextStyle(font: boldFont, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(color: PdfColors.blue800),
      cellStyle: pw.TextStyle(font: font, fontSize: 10),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerLeft,
        5: pw.Alignment.centerRight,
      },
    );
  }
}
