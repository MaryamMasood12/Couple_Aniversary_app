import 'package:flutter/material.dart';

/// Settings option model
class SettingsItemModel {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  const SettingsItemModel({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
    this.trailing,
  });
}
