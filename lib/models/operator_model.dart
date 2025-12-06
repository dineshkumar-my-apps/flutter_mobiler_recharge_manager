import 'package:flutter/material.dart';

class OperatorModel {
  final String name;
  final Color color;
  final IconData icon;

  const OperatorModel({
    required this.name,
    required this.color,
    required this.icon,
  });

  static const List<OperatorModel> operators = [
    OperatorModel(
      name: 'Jio',
      color: Color(0xFF0066CC),
      icon: Icons.signal_cellular_alt,
    ),
    OperatorModel(
      name: 'Airtel',
      color: Color(0xFFE60000),
      icon: Icons.signal_cellular_4_bar,
    ),
    OperatorModel(
      name: 'Vi',
      color: Color(0xFF9C27B0),
      icon: Icons.network_cell,
    ),
    OperatorModel(
      name: 'BSNL',
      color: Color(0xFF1976D2),
      icon: Icons.cell_tower,
    ),
    OperatorModel(
      name: 'MTNL',
      color: Color(0xFF00897B),
      icon: Icons.settings_input_antenna,
    ),
  ];

  static OperatorModel getByName(String name) {
    return operators.firstWhere(
      (op) => op.name.toLowerCase() == name.toLowerCase(),
      orElse: () => operators[0],
    );
  }

  static Color getColorByName(String name) {
    return getByName(name).color;
  }
}
