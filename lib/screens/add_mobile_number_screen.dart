import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mobile_number_model.dart';
import '../providers/mobile_number_provider.dart';
import '../widgets/operator_dropdown.dart';

class AddMobileNumberScreen extends StatefulWidget {
  const AddMobileNumberScreen({super.key});

  @override
  State<AddMobileNumberScreen> createState() => _AddMobileNumberScreenState();
}

class _AddMobileNumberScreenState extends State<AddMobileNumberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  String? _operator;
  bool _isFamily = false;
  String _relationship = 'Friend';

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
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  void _saveNumber() {
    if (_formKey.currentState!.validate()) {
      final newNumber = MobileNumberModel(
        name: _nameController.text,
        number: _numberController.text,
        operator: _operator!,
        isFamily: _isFamily,
        relationship: _isFamily ? _relationship : '',
      );

      Provider.of<MobileNumberProvider>(
        context,
        listen: false,
      ).addMobileNumber(newNumber);

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Mobile Number'),
        actions: [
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
              child: const Text('Save Number'),
            ),
          ],
        ),
      ),
    );
  }
}
