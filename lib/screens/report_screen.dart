import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../providers/mobile_number_provider.dart';
import '../providers/recharge_provider.dart';
import '../services/pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_card.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Consumer2<MobileNumberProvider, RechargeProvider>(
        builder: (context, mobileProvider, rechargeProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildReportCard(
                context,
                title: 'Full Recharge Report',
                description:
                    'Download a complete history of all recharges across all numbers.',
                icon: Icons.description,
                color: AppTheme.primaryBlue,
                onTap: () async {
                  final pdfData = await PdfService.generateRechargeReport(
                    mobileProvider.mobileNumbers,
                    rechargeProvider.recharges,
                  );
                  await Printing.layoutPdf(
                    onLayout: (format) async => pdfData,
                    name: 'Full_Recharge_Report.pdf',
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Mobile-Wise Reports',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...mobileProvider.mobileNumbers.map((mobile) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildReportCard(
                    context,
                    title: mobile.name,
                    description: '${mobile.number} (${mobile.operator})',
                    icon: Icons.phone_android,
                    color: AppTheme.accentPurple,
                    onTap: () async {
                      final pdfData = await PdfService.generateMobileWiseReport(
                        mobile,
                        rechargeProvider.recharges,
                      );
                      await Printing.layoutPdf(
                        onLayout: (format) async => pdfData,
                        name: '${mobile.name}_Report.pdf',
                      );
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedCard(
      index: 0,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.download_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
