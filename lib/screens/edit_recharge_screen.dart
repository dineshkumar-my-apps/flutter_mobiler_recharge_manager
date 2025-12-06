import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';
import '../providers/recharge_provider.dart';
import '../widgets/confirmation_dialog.dart';
import '../theme/app_theme.dart';

class EditRechargeScreen extends StatefulWidget {
  final RechargeModel recharge;
  final MobileNumberModel mobileNumber;

  const EditRechargeScreen({
    super.key,
    required this.recharge,
    required this.mobileNumber,
  });

  @override
  State<EditRechargeScreen> createState() => _EditRechargeScreenState();
}

class _EditRechargeScreenState extends State<EditRechargeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _planNameController;
  late TextEditingController _validityController;
  late DateTime _rechargeDate;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.recharge.amount.toString(),
    );
    _planNameController = TextEditingController(text: widget.recharge.planName);
    _validityController = TextEditingController(
      text: widget.recharge.validityDays.toString(),
    );
    _rechargeDate = widget.recharge.rechargeDate;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _planNameController.dispose();
    _validityController.dispose();
    super.dispose();
  }

  void _saveRecharge() {
    if (_formKey.currentState!.validate()) {
      final validity = int.parse(_validityController.text);
      final expiryDate = _rechargeDate.add(Duration(days: validity));

      final updatedRecharge = RechargeModel(
        id: widget.recharge.id,
        mobileId: widget.mobileNumber.id!,
        amount: double.parse(_amountController.text),
        planName: _planNameController.text,
        validityDays: validity,
        rechargeDate: _rechargeDate,
        expiryDate: expiryDate,
      );

      Provider.of<RechargeProvider>(
        context,
        listen: false,
      ).updateRecharge(updatedRecharge);

      Navigator.pop(context);
    }
  }

  void _deleteRecharge() {
    ConfirmationDialog.show(
      context,
      title: 'Delete Recharge',
      message: 'Are you sure you want to delete this recharge record?',
      onConfirm: () {
        Provider.of<RechargeProvider>(
          context,
          listen: false,
        ).deleteRecharge(widget.recharge.id!, widget.mobileNumber.id!);
        Navigator.pop(context);
        Navigator.pop(context);
      },
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _rechargeDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppTheme.primaryBlue),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _rechargeDate) {
      setState(() {
        _rechargeDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Recharge'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: AppTheme.dangerRed),
            onPressed: _deleteRecharge,
          ),
          TextButton(onPressed: _saveRecharge, child: const Text('SAVE')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // Number Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                      child: Text(
                        widget.mobileNumber.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.mobileNumber.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.mobileNumber.number,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Recharge Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixIcon: Icon(Icons.currency_rupee),
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter amount';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _planNameController,
              decoration: const InputDecoration(
                labelText: 'Plan Name',
                prefixIcon: Icon(Icons.card_membership),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter plan name';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _validityController,
              decoration: const InputDecoration(
                labelText: 'Validity (Days)',
                prefixIcon: Icon(Icons.calendar_month),
                suffixText: 'days',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter validity';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () => _selectDate(context),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Recharge Date',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  DateFormat('dd MMM yyyy').format(_rechargeDate),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveRecharge,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Update Recharge'),
            ),
          ],
        ),
      ),
    );
  }
}
