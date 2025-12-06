import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recharge_provider.dart';
import '../providers/mobile_number_provider.dart';
import '../models/operator_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_card.dart';

class TotalExpenseScreen extends StatelessWidget {
  const TotalExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Total Expenses')),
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
              // Total Expense Card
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
                      Text(
                        '₹${totalExpense.toStringAsFixed(2)}',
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
              const SizedBox(height: 32),

              // My Numbers Section
              _buildExpenseSection(
                context,
                'My Numbers',
                myTotal,
                myNumbers,
                rechargeProvider,
                1,
              ),

              const SizedBox(height: 24),

              // Family Numbers Section
              _buildExpenseSection(
                context,
                'Family Numbers',
                familyTotal,
                familyNumbers,
                rechargeProvider,
                myNumbers.length + 1,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildExpenseSection(
    BuildContext context,
    String title,
    double total,
    List<dynamic> numbers,
    RechargeProvider provider,
    int startIndex,
  ) {
    if (numbers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '₹${total.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...numbers.asMap().entries.map((entry) {
          final index = entry.key;
          final n = entry.value;
          final expense = provider.getExpenseForMobile(n.id!);
          final operatorColor = OperatorModel.getColorByName(n.operator);

          return AnimatedCard(
            index: startIndex + index,
            child: Card(
              margin: const EdgeInsets.only(bottom: 8),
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
                          n.name[0].toUpperCase(),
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
                            n.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.phone_android,
                                size: 14,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                n.number,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${expense.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBlue,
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
  }
}
