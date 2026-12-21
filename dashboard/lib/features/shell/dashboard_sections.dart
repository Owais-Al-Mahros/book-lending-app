import 'package:flutter/material.dart';

enum DashboardSection {
  overview('Overview', Icons.dashboard_outlined),
  orders('Orders', Icons.receipt_long_outlined),
  addBook('Add Book', Icons.add_box_outlined);

  const DashboardSection(this.label, this.icon);

  final String label;
  final IconData icon;
}
