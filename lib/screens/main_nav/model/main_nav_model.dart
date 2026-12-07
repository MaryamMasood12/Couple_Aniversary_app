import 'package:flutter/material.dart';

/// Navigation item model for main bottom bar
class NavItemModel {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavItemModel({
    required this.index,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
