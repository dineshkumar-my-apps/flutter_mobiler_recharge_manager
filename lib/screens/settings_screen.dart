import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';
import '../db/data_seeder.dart';
import '../providers/mobile_number_provider.dart';
import '../providers/recharge_provider.dart';
import '../services/pdf_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Appearance',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppTheme.primaryBlue),
          ),
          const SizedBox(height: 12),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Card(
                child: SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark theme'),
                  secondary: Icon(
                    themeProvider.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                    color: AppTheme.primaryBlue,
                  ),
                  value: themeProvider.isDarkMode,
                  onChanged: (value) {
                    themeProvider.toggleTheme(value);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Data Management',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppTheme.primaryBlue),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.file_upload,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  title: const Text('Export Data'),
                  subtitle: const Text('Coming Soon'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Export feature coming soon!'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.file_download,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  title: const Text('Import Data'),
                  subtitle: const Text('Coming Soon'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Import feature coming soon!'),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.dataset,
                      color: AppTheme.accentPurple,
                    ),
                  ),
                  title: const Text('Load Sample Data'),
                  subtitle: const Text('Adds dummy data for testing'),
                  onTap: () async {
                    await DataSeeder.seedData();
                    if (context.mounted) {
                      await Provider.of<MobileNumberProvider>(
                        context,
                        listen: false,
                      ).fetchMobileNumbers();
                      await Provider.of<RechargeProvider>(
                        context,
                        listen: false,
                      ).fetchRecharges();
                      final ids = Provider.of<MobileNumberProvider>(
                        context,
                        listen: false,
                      ).mobileNumbers.map((m) => m.id!).toList();
                      await Provider.of<RechargeProvider>(
                        context,
                        listen: false,
                      ).loadAllLatestRecharges(ids);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sample data loaded successfully!'),
                          backgroundColor: AppTheme.successGreen,
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf,
                      color: Colors.orange,
                    ),
                  ),
                  title: const Text('Download Monthly Statement'),
                  subtitle: const Text('Generate PDF for a specific month'),
                  onTap: () async {
                    final now = DateTime.now();
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(2020),
                      lastDate: now,
                      helpText: 'SELECT MONTH',
                      initialDatePickerMode: DatePickerMode.year,
                    );

                    if (selectedDate != null && context.mounted) {
                      final mobileProvider = Provider.of<MobileNumberProvider>(
                        context,
                        listen: false,
                      );
                      final rechargeProvider = Provider.of<RechargeProvider>(
                        context,
                        listen: false,
                      );

                      final pdfData = await PdfService.generateMonthlyStatement(
                        selectedDate.month,
                        selectedDate.year,
                        mobileProvider.mobileNumbers,
                        rechargeProvider.recharges,
                      );

                      await Printing.layoutPdf(
                        onLayout: (format) async => pdfData,
                        name:
                            'Statement_${selectedDate.month}_${selectedDate.year}.pdf',
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'About',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppTheme.primaryBlue),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Icon(
                    Icons.phone_android,
                    size: 48,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'NextRecharge',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Version 1.0.0',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Manage your mobile recharges with ease',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
