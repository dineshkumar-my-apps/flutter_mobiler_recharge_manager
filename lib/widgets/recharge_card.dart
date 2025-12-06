import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';
import '../models/operator_model.dart';
import '../widgets/expiry_progress.dart';
import '../theme/app_theme.dart';

class RechargeCard extends StatelessWidget {
  final MobileNumberModel mobileNumber;
  final RechargeModel? latestRecharge;
  final VoidCallback onTap;
  final VoidCallback onAddRecharge;

  const RechargeCard({
    super.key,
    required this.mobileNumber,
    this.latestRecharge,
    required this.onTap,
    required this.onAddRecharge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final operatorColor = OperatorModel.getColorByName(mobileNumber.operator);

    int daysLeft = 0;
    int totalDays = 0;

    if (latestRecharge != null) {
      final now = DateTime.now();
      final expiry = latestRecharge!.expiryDate;
      daysLeft = expiry.difference(now).inDays;
      totalDays = latestRecharge!.validityDays;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            boxShadow: isDark ? AppTheme.cardShadowDark : AppTheme.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Avatar with operator color
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            operatorColor,
                            operatorColor.withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: operatorColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          mobileNumber.name[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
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
                            mobileNumber.name,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: operatorColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      OperatorModel.getByName(
                                        mobileNumber.operator,
                                      ).icon,
                                      size: 12,
                                      color: operatorColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      mobileNumber.operator,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: operatorColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (mobileNumber.isFamily) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    mobileNumber.relationship,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (latestRecharge != null)
                      ExpiryProgress(
                        daysLeft: daysLeft > 0 ? daysLeft : 0,
                        totalDays: totalDays,
                        size: 56,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mobile Number',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mobileNumber.number,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onAddRecharge,
                        icon: Icon(
                          Icons.add_circle,
                          color: theme.colorScheme.primary,
                          size: 32,
                        ),
                        tooltip: 'Add Recharge',
                      ),
                    ],
                  ),
                ),
                if (latestRecharge != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Last Recharge',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat(
                              'dd MMM yyyy',
                            ).format(latestRecharge!.rechargeDate),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Amount', style: theme.textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text(
                            '₹${latestRecharge!.amount.toStringAsFixed(0)}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: daysLeft > 15
                          ? AppTheme.successGreen.withOpacity(0.1)
                          : daysLeft >= 7
                          ? AppTheme.warningOrange.withOpacity(0.1)
                          : AppTheme.dangerRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: daysLeft > 15
                              ? AppTheme.successGreen
                              : daysLeft >= 7
                              ? AppTheme.warningOrange
                              : AppTheme.dangerRed,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Expires: ${DateFormat('dd MMM yyyy').format(latestRecharge!.expiryDate)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: daysLeft > 15
                                ? AppTheme.successGreen
                                : daysLeft >= 7
                                ? AppTheme.warningOrange
                                : AppTheme.dangerRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
