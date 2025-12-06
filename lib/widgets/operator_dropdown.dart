import 'package:flutter/material.dart';
import '../models/operator_model.dart';

class OperatorDropdown extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const OperatorDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(
        labelText: 'Operator',
        prefixIcon: Icon(Icons.sim_card),
      ),
      items: OperatorModel.operators.map((operator) {
        return DropdownMenuItem<String>(
          value: operator.name,
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: operator.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(operator.icon, color: operator.color, size: 18),
              ),
              const SizedBox(width: 12),
              Text(operator.name),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select an operator';
        }
        return null;
      },
    );
  }
}
