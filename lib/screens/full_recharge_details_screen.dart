import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/mobile_number_model.dart';
import '../models/operator_model.dart';
import '../providers/recharge_provider.dart';
import '../providers/mobile_number_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_card.dart';
import '../widgets/confirmation_dialog.dart';
import 'add_recharge_screen.dart';
import 'edit_mobile_number_screen.dart';
import 'edit_recharge_screen.dart';

class FullRechargeDetailsScreen extends StatefulWidget {
  final MobileNumberModel mobileNumber;
  const FullRechargeDetailsScreen({super.key, required this.mobileNumber});

  @override
  State<FullRechargeDetailsScreen> createState() =>
      _FullRechargeDetailsScreenState();
}

class _FullRechargeDetailsScreenState extends State<FullRechargeDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<RechargeProvider>(
        context,
        listen: false,
      ).fetchRechargesForMobile(widget.mobileNumber.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final operatorColor = OperatorModel.getColorByName(
      widget.mobileNumber.operator,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [operatorColor, operatorColor.withOpacity(0.7)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsetsGeometry.only(top: 20),
                          child: Hero(
                            tag: 'avatar_${widget.mobileNumber.id}',
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text(
                                  widget.mobileNumber.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.mobileNumber.number +
                              " (" +
                              widget.mobileNumber.operator +
                              ")",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditMobileNumberScreen(
                        mobileNumber: widget.mobileNumber,
                      ),
                    ),
                  );
                  if (mounted) setState(() {});
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: () {
                  ConfirmationDialog.show(
                    context,
                    title: 'Delete Mobile Number',
                    message:
                        'Are you sure you want to delete this number? All recharge history will be deleted.',
                    onConfirm: () {
                      Provider.of<MobileNumberProvider>(
                        context,
                        listen: false,
                      ).deleteMobileNumber(widget.mobileNumber.id!);
                      Provider.of<RechargeProvider>(
                        context,
                        listen: false,
                      ).deleteAllRecharge(widget.mobileNumber.id!);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer<RechargeProvider>(
                builder: (context, provider, child) {
                  final recharges =
                      provider.recharges
                          .where((r) => r.mobileId == widget.mobileNumber.id)
                          .toList()
                        ..sort(
                          (a, b) => b.rechargeDate.compareTo(a.rechargeDate),
                        );
                  final totalSpent = provider.getExpenseForMobile(
                    widget.mobileNumber.id!,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Spent',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '₹${totalSpent.toStringAsFixed(2)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryBlue,
                                        ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: AppTheme.primaryBlue,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Recharge History',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (recharges.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text(
                              'No recharge history',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        ...recharges.asMap().entries.map((entry) {
                          final index = entry.key;
                          final recharge = entry.value;
                          final daysLeft = recharge.expiryDate
                              .difference(DateTime.now())
                              .inDays;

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
                                  child: Icon(
                                    Icons.receipt,
                                    color: operatorColor,
                                  ),
                                ),
                                title: Text(recharge.planName),
                                subtitle: Text(
                                  DateFormat(
                                    'dd MMM yyyy',
                                  ).format(recharge.rechargeDate),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${recharge.amount.toStringAsFixed(0)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        Text(
                                          daysLeft > 0
                                              ? '$daysLeft days left'
                                              : 'Expired',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: daysLeft > 0
                                                ? AppTheme.successGreen
                                                : AppTheme.dangerRed,
                                          ),
                                        ),
                                      ],
                                    ),
                                    PopupMenuButton(
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, size: 18),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                size: 18,
                                                color: AppTheme.dangerRed,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: AppTheme.dangerRed,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      onSelected: (value) async {
                                        if (value == 'edit') {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  EditRechargeScreen(
                                                    recharge: recharge,
                                                    mobileNumber:
                                                        widget.mobileNumber,
                                                  ),
                                            ),
                                          );
                                          if (mounted) setState(() {});
                                        } else if (value == 'delete') {
                                          ConfirmationDialog.show(
                                            context,
                                            title: 'Delete Recharge',
                                            message:
                                                'Are you sure you want to delete this recharge record?',
                                            onConfirm: () {
                                              provider.deleteRecharge(
                                                recharge.id!,
                                                widget.mobileNumber.id!,
                                              );
                                              setState(() {});
                                            },
                                          );
                                        }
                                      },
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddRechargeScreen(mobileNumber: widget.mobileNumber),
            ),
          );
          if (mounted) setState(() {});
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Recharge'),
      ),
    );
  }
}
