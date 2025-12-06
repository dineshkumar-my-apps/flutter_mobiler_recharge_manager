import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';
import '../providers/recharge_provider.dart';
import '../theme/app_theme.dart';

class AddRechargeScreen extends StatefulWidget {
  final MobileNumberModel mobileNumber;

  const AddRechargeScreen({super.key, required this.mobileNumber});

  @override
  State<AddRechargeScreen> createState() => _AddRechargeScreenState();
}

class _AddRechargeScreenState extends State<AddRechargeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _planNameController = TextEditingController();
  final _validityController = TextEditingController();
  DateTime _rechargeDate = DateTime.now();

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

      final newRecharge = RechargeModel(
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
      ).addRecharge(newRecharge);

      Navigator.pop(context);
    }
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
        title: Text('Add Recharge'),
        actions: [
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
                        style: TextStyle(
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
              child: const Text('Save Recharge'),
            ),
          ],
        ),
      ),
    );
  }
}
