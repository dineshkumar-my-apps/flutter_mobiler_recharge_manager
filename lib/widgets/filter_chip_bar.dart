import 'package:flutter/material.dart';
import '../models/operator_model.dart';
import '../theme/app_theme.dart';

class FilterChipBar extends StatelessWidget {
  final int? selectedMobileId;
  final String? selectedOperator;
  final List<Map<String, dynamic>> mobileNumbers;
  final Function(int?) onMobileSelected;
  final Function(String?) onOperatorSelected;
  final VoidCallback onClearFilters;

  const FilterChipBar({
    super.key,
    this.selectedMobileId,
    this.selectedOperator,
    required this.mobileNumbers,
    required this.onMobileSelected,
    required this.onOperatorSelected,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final hasFilters = selectedMobileId != null || selectedOperator != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list, size: 20),
              const SizedBox(width: 8),
              Text('Filters', style: Theme.of(context).textTheme.titleSmall),
              const Spacer(),
              if (hasFilters)
                TextButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Mobile Number Filter
                PopupMenuButton<int?>(
                  child: Chip(
                    avatar: const Icon(Icons.phone_android, size: 18),
                    label: Text(
                      selectedMobileId != null
                          ? mobileNumbers.firstWhere(
                              (m) => m['id'] == selectedMobileId,
                              orElse: () => {'name': 'Number'},
                            )['name']
                          : 'All Numbers',
                    ),
                    backgroundColor: selectedMobileId != null
                        ? AppTheme.primaryBlue.withOpacity(0.1)
                        : null,
                  ),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: null,
                      child: Text('All Numbers'),
                    ),
                    ...mobileNumbers.map(
                      (mobile) => PopupMenuItem(
                        value: mobile['id'],
                        child: Text(mobile['name']),
                      ),
                    ),
                  ],
                  onSelected: onMobileSelected,
                ),
                const SizedBox(width: 8),
                // Operator Filter
                PopupMenuButton<String?>(
                  child: Chip(
                    avatar: const Icon(Icons.sim_card, size: 18),
                    label: Text(selectedOperator ?? 'All Operators'),
                    backgroundColor: selectedOperator != null
                        ? AppTheme.primaryBlue.withOpacity(0.1)
                        : null,
                  ),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: null,
                      child: Text('All Operators'),
                    ),
                    ...OperatorModel.operators.map(
                      (op) => PopupMenuItem(
                        value: op.name,
                        child: Row(
                          children: [
                            Icon(op.icon, size: 16, color: op.color),
                            const SizedBox(width: 8),
                            Text(op.name),
                          ],
                        ),
                      ),
                    ),
                  ],
                  onSelected: onOperatorSelected,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
