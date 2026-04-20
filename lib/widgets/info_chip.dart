import 'package:flutter/material.dart';
import 'glass_card.dart';

class InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const InfoChip({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GlassPill(icon: icon, label: label);
  }
}
