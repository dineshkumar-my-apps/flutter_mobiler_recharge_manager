import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/mobile_number_provider.dart';
import '../providers/recharge_provider.dart';
import '../models/operator_model.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_card.dart';

class ExpirySoonListScreen extends StatelessWidget {
  const ExpirySoonListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expiring Soon')),
      body: Consumer2<MobileNumberProvider, RechargeProvider>(
        builder: (context, mobileProvider, rechargeProvider, child) {
          final expiringItems = <Map<String, dynamic>>[];
          final now = DateTime.now();

          for (var mobile in mobileProvider.mobileNumbers) {
            final latest = rechargeProvider.latestRecharges[mobile.id];
            if (latest != null) {
              final daysLeft = latest.expiryDate.difference(now).inDays;
              if (daysLeft >= 0 && daysLeft <= 7) {
                expiringItems.add({
                  'mobile': mobile,
                  'recharge': latest,
                  'daysLeft': daysLeft,
                });
              }
            }
          }

          if (expiringItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: AppTheme.successGreen.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No plans expiring soon',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: expiringItems.length,
            itemBuilder: (context, index) {
              final item = expiringItems[index];
              final mobile = item['mobile'];
              final recharge = item['recharge'];
              final daysLeft = item['daysLeft'];
              final operatorColor = OperatorModel.getColorByName(
                mobile.operator,
              );

              return AnimatedCard(
                index: index,
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: operatorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          mobile.name[0].toUpperCase(),
                          style: TextStyle(
                            color: operatorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    title: Text(mobile.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${mobile.number} (${mobile.operator})'),
                        Text(
                          recharge.planName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('dd MMM').format(recharge.expiryDate),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$daysLeft days left',
                          style: const TextStyle(
                            color: AppTheme.dangerRed,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
