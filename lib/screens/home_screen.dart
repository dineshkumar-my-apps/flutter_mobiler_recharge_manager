import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mobile_number_provider.dart';
import '../providers/recharge_provider.dart';
import '../widgets/recharge_card.dart';
import '../widgets/animated_card.dart';
import '../widgets/alert_banner.dart';
import '../widgets/summary_card.dart';
import '../theme/app_theme.dart';
import 'add_mobile_number_screen.dart';
import 'add_recharge_screen.dart';
import 'full_recharge_details_screen.dart';

import 'expiry_soon_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final mobileProvider = Provider.of<MobileNumberProvider>(
      context,
      listen: false,
    );
    final rechargeProvider = Provider.of<RechargeProvider>(
      context,
      listen: false,
    );

    await mobileProvider.fetchMobileNumbers();
    final ids = mobileProvider.mobileNumbers.map((m) => m.id!).toList();
    await rechargeProvider.loadAllLatestRecharges(ids);
    await rechargeProvider.fetchRecharges();
  }

  Future<void> _refresh() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<MobileNumberProvider, RechargeProvider>(
        builder: (context, mobileProvider, rechargeProvider, child) {
          final myNumbers = mobileProvider.myNumbers;
          final familyNumbers = mobileProvider.familyNumbers;
          final totalExpense = rechargeProvider.getTotalExpense();

          // Check for expiring plans
          final expiringNumbers = mobileProvider.mobileNumbers.where((number) {
            final latest = rechargeProvider.latestRecharges[number.id];
            if (latest != null) {
              final daysLeft = latest.expiryDate
                  .difference(DateTime.now())
                  .inDays;
              return daysLeft >= 0 && daysLeft <= 7;
            }
            return false;
          }).toList();

          if (mobileProvider.mobileNumbers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.phone_android_outlined,
                    size: 80,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No mobile numbers added yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first number to get started',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddMobileNumberScreen(),
                        ),
                      );
                      _loadData();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Mobile Number'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                // Alert Banner
                if (expiringNumbers.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ExpirySoonListScreen(),
                        ),
                      );
                    },
                    child: AlertBanner(
                      message:
                          '${expiringNumbers.length} plan(s) expiring soon!',
                      icon: Icons.warning_amber_rounded,
                      color: AppTheme.warningOrange,
                    ),
                  ),

                // Summary Cards
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedCard(
                          index: 0,
                          child: SummaryCard(
                            title: 'Total Numbers',
                            value: mobileProvider.mobileNumbers.length
                                .toString(),
                            icon: Icons.phone_android,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedCard(
                          index: 1,
                          child: SummaryCard(
                            title: 'Total Spent',
                            value: '₹${totalExpense.toStringAsFixed(0)}',
                            icon: Icons.account_balance_wallet,
                            color: AppTheme.accentPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // My Numbers Section
                if (myNumbers.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'My Numbers',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ...myNumbers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final number = entry.value;
                    final latest = rechargeProvider.latestRecharges[number.id];
                    return AnimatedCard(
                      index: index,
                      child: RechargeCard(
                        mobileNumber: number,
                        latestRecharge: latest,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullRechargeDetailsScreen(
                                mobileNumber: number,
                              ),
                            ),
                          ).then((_) => _loadData());
                        },
                        onAddRecharge: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddRechargeScreen(mobileNumber: number),
                            ),
                          );
                          _loadData();
                        },
                      ),
                    );
                  }),
                ],

                // Family Numbers Section
                if (familyNumbers.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: Text(
                      'Family Numbers',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ...familyNumbers.asMap().entries.map((entry) {
                    final index = entry.key + myNumbers.length;
                    final number = entry.value;
                    final latest = rechargeProvider.latestRecharges[number.id];
                    return AnimatedCard(
                      index: index,
                      child: RechargeCard(
                        mobileNumber: number,
                        latestRecharge: latest,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullRechargeDetailsScreen(
                                mobileNumber: number,
                              ),
                            ),
                          ).then((_) => _loadData());
                        },
                        onAddRecharge: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddRechargeScreen(mobileNumber: number),
                            ),
                          );
                          _loadData();
                        },
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMobileNumberScreen(),
            ),
          );
          _loadData();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Number'),
      ),
    );
  }
}
