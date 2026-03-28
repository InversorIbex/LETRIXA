import 'package:flutter/material.dart';

class TutorialStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String? imagePath;
  final Widget? customWidget;

  TutorialStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.imagePath,
    this.customWidget,
  });
}