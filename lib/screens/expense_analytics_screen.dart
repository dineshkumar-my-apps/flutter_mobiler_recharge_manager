import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recharge_provider.dart';
import '../providers/mobile_number_provider.dart';
import '../models/operator_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counter.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/animated_card.dart';

class ExpenseAnalyticsScreen extends StatefulWidget {
  const ExpenseAnalyticsScreen({super.key});

  @override
  State<ExpenseAnalyticsScreen> createState() => _ExpenseAnalyticsScreenState();
}

class _ExpenseAnalyticsScreenState extends State<ExpenseAnalyticsScreen> {
  Map<String, double> _monthlyExpenses = {};

  @override
  void initState() {
    super.initState();
    _loadMonthlyExpenses();
  }

  Future<void> _loadMonthlyExpenses() async {
    final expenses = await Provider.of<RechargeProvider>(
      context,
      listen: false,
    ).getMonthlyExpenses();
    setState(() => _monthlyExpenses = expenses);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<RechargeProvider, MobileNumberProvider>(
        builder: (context, rechargeProvider, mobileProvider, child) {
          final totalExpense = rechargeProvider.getTotalExpense();
          final myNumbers = mobileProvider.myNumbers;
          final familyNumbers = mobileProvider.familyNumbers;

          double myTotal = 0;
          for (var n in myNumbers) {
            myTotal += rechargeProvider.getExpenseForMobile(n.id!);
          }

          double familyTotal = 0;
          for (var n in familyNumbers) {
            familyTotal += rechargeProvider.getExpenseForMobile(n.id!);
          }

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              AnimatedCard(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: AppTheme.lightGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        size: 48,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Total Expense',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      AnimatedCounter(
                        value: totalExpense,
                        prefix: '₹',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AnimatedCard(
                      index: 1,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.person,
                                color: AppTheme.primaryBlue,
                                size: 32,
                              ),
                              const SizedBox(height: 12),
                              const Text('Personal'),
                              const SizedBox(height: 8),
                              AnimatedCounter(
                                value: myTotal,
                                prefix: '₹',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryBlue,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedCard(
                      index: 2,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.family_restroom,
                                color: AppTheme.accentPurple,
                                size: 32,
                              ),
                              const SizedBox(height: 12),
                              const Text('Family'),
                              const SizedBox(height: 8),
                              AnimatedCounter(
                                value: familyTotal,
                                prefix: '₹',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.accentPurple,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Monthly Spending',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              AnimatedCard(
                index: 3,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: MonthlyChart(monthlyData: _monthlyExpenses),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Expense by Number',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...mobileProvider.mobileNumbers.asMap().entries.map((entry) {
                final index = entry.key;
                final mobile = entry.value;
                final expense = rechargeProvider.getExpenseForMobile(
                  mobile.id!,
                );
                final operatorColor = OperatorModel.getColorByName(
                  mobile.operator,
                );
                final percentage = totalExpense > 0
                    ? (expense / totalExpense)
                    : 0.0;

                return AnimatedCard(
                  index: index + 4,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      mobile.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      mobile.operator,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedCounter(
                                value: expense,
                                prefix: '₹',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryBlue,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: percentage,
                              minHeight: 8,
                              backgroundColor: operatorColor.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                operatorColor,
                              ),
                            ),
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
    );
  }
}
