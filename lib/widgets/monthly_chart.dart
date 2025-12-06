import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class MonthlyChart extends StatelessWidget {
  final Map<String, double> monthlyData;
  final double maxHeight;

  const MonthlyChart({
    super.key,
    required this.monthlyData,
    this.maxHeight = 200,
  });

  @override
  Widget build(BuildContext context) {
    if (monthlyData.isEmpty) {
      return SizedBox(
        height: maxHeight,
        child: Center(
          child: Text(
            'No data available',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final maxValue = monthlyData.values.reduce((a, b) => a > b ? a : b);
    final sortedEntries = monthlyData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return SizedBox(
      height: maxHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: sortedEntries.map((entry) {
          final percentage = entry.value / maxValue;
          final barHeight = maxHeight * 0.7 * percentage;
          final month = DateFormat(
            'MMM',
          ).format(DateTime.parse('${entry.key}-01'));

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '₹${entry.value.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppTheme.primaryBlue, AppTheme.accentPurple],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(month, style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
