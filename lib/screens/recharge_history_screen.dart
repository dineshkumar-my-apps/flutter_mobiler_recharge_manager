import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/recharge_provider.dart';
import '../providers/mobile_number_provider.dart';
import '../models/operator_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/filter_chip_bar.dart';

class RechargeHistoryScreen extends StatefulWidget {
  const RechargeHistoryScreen({super.key});

  @override
  State<RechargeHistoryScreen> createState() => _RechargeHistoryScreenState();
}

class _RechargeHistoryScreenState extends State<RechargeHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<RechargeProvider>(context, listen: false).fetchRecharges();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<RechargeProvider, MobileNumberProvider>(
        builder: (context, rechargeProvider, mobileProvider, child) {
          final recharges = rechargeProvider.recharges;
          final mobileNumbers = mobileProvider.mobileNumbers;

          if (recharges.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 80,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No recharge history found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a recharge to see it here',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          // Apply filters
          var filteredRecharges = recharges;
          if (rechargeProvider.filterMobileId != null) {
            filteredRecharges = filteredRecharges
                .where((r) => r.mobileId == rechargeProvider.filterMobileId)
                .toList();
          }
          if (rechargeProvider.filterOperator != null) {
            final operatorMobileIds = mobileNumbers
                .where((m) => m.operator == rechargeProvider.filterOperator)
                .map((m) => m.id)
                .toList();
            filteredRecharges = filteredRecharges
                .where((r) => operatorMobileIds.contains(r.mobileId))
                .toList();
          }

          // Group recharges by date
          final groupedRecharges = <String, List<dynamic>>{};
          for (var recharge in filteredRecharges) {
            final dateKey = DateFormat(
              'dd MMM yyyy',
            ).format(recharge.rechargeDate);
            if (!groupedRecharges.containsKey(dateKey)) {
              groupedRecharges[dateKey] = [];
            }
            groupedRecharges[dateKey]!.add(recharge);
          }

          final sortedDates = groupedRecharges.keys.toList()
            ..sort((a, b) {
              final dateA = DateFormat('dd MMM yyyy').parse(a);
              final dateB = DateFormat('dd MMM yyyy').parse(b);
              return dateB.compareTo(dateA);
            });

          return Column(
            children: [
              FilterChipBar(
                selectedMobileId: rechargeProvider.filterMobileId,
                selectedOperator: rechargeProvider.filterOperator,
                mobileNumbers: mobileNumbers
                    .map((m) => {'id': m.id, 'name': m.name})
                    .toList(),
                onMobileSelected: (id) => rechargeProvider.setMobileFilter(id),
                onOperatorSelected: (op) =>
                    rechargeProvider.setOperatorFilter(op),
                onClearFilters: () => rechargeProvider.clearFilters(),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80, top: 16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, dateIndex) {
                    final dateKey = sortedDates[dateIndex];
                    final dateRecharges = groupedRecharges[dateKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            dateKey,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        ...dateRecharges.asMap().entries.map((entry) {
                          final index = entry.key;
                          final recharge = entry.value;
                          if (mobileNumbers.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          final mobile = mobileNumbers.firstWhere(
                            (m) => m.id == recharge.mobileId,
                            orElse: () => mobileNumbers.first,
                          );

                          final operatorColor = OperatorModel.getColorByName(
                            mobile.operator,
                          );
                          final daysLeft = recharge.expiryDate
                              .difference(DateTime.now())
                              .inDays;

                          return AnimatedCard(
                            index: index,
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            operatorColor,
                                            operatorColor.withOpacity(0.7),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          mobile.name[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            mobile.name,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            recharge.planName,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.calendar_today,
                                                size: 12,
                                                color: daysLeft > 0
                                                    ? AppTheme.successGreen
                                                    : AppTheme.dangerRed,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Exp: ${DateFormat('dd MMM').format(recharge.expiryDate)}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: daysLeft > 0
                                                      ? AppTheme.successGreen
                                                      : AppTheme.dangerRed,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${recharge.amount.toStringAsFixed(0)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.primaryBlue,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: operatorColor.withOpacity(
                                              0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            mobile.operator,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: operatorColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
