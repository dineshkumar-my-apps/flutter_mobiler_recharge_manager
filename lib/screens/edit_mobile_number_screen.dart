import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mobile_number_model.dart';
import '../providers/mobile_number_provider.dart';
import '../widgets/operator_dropdown.dart';
import '../widgets/confirmation_dialog.dart';
import '../theme/app_theme.dart';

class EditMobileNumberScreen extends StatefulWidget {
  final MobileNumberModel mobileNumber;

  const EditMobileNumberScreen({super.key, required this.mobileNumber});

  @override
  State<EditMobileNumberScreen> createState() => _EditMobileNumberScreenState();
}

class _EditMobileNumberScreenState extends State<EditMobileNumberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _numberController;
  late String? _operator;
  late bool _isFamily;
  late String _relationship;

  final List<String> _relationships = [
    'Father',
    'Mother',
    'Wife',
    'Husband',
    'Brother',
    'Sister',
    'Son',
    'Daughter',
    'Friend',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.mobileNumber.name);
    _numberController = TextEditingController(text: widget.mobileNumber.number);
    _operator = widget.mobileNumber.operator;
    _isFamily = widget.mobileNumber.isFamily;
    _relationship = widget.mobileNumber.relationship.isNotEmpty
        ? widget.mobileNumber.relationship
        : 'Friend';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  void _saveNumber() {
    if (_formKey.currentState!.validate()) {
      final updatedNumber = MobileNumberModel(
        id: widget.mobileNumber.id,
        name: _nameController.text,
        number: _numberController.text,
        operator: _operator!,
        isFamily: _isFamily,
        relationship: _isFamily ? _relationship : '',
      );

      Provider.of<MobileNumberProvider>(
        context,
        listen: false,
      ).updateMobileNumber(updatedNumber);

      Navigator.pop(context);
    }
  }

  void _deleteNumber() {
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
        Navigator.pop(context);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mobile Number'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: AppTheme.dangerRed),
            onPressed: _deleteNumber,
          ),
          TextButton(onPressed: _saveNumber, child: const Text('SAVE')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Text(
              'Number Details',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _numberController,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              keyboardType: TextInputType.phone,
              maxLength: 10,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a mobile number';
                }
                if (value.length != 10) {
                  return 'Please enter a valid 10-digit number';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            OperatorDropdown(
              value: _operator,
              onChanged: (value) {
                setState(() {
                  _operator = value;
                });
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Family Member',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Is this a family member?'),
              subtitle: const Text('Add relationship details'),
              value: _isFamily,
              onChanged: (value) {
                setState(() {
                  _isFamily = value;
                });
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            if (_isFamily) ...[
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _relationship,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  prefixIcon: Icon(Icons.family_restroom),
                ),
                items: _relationships.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _relationship = newValue!;
                  });
                },
              ),
            ],
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveNumber,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Update Number'),
            ),
          ],
        ),
      ),
    );
  }
}
