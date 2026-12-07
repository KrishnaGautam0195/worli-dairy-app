import 'package:flutter/material.dart';

class ProductSampleItem {
  final String id;
  final String name;
  final String category;
  final String unit;
  final String priceLabel;
  final String shortDescription;
  final String fullDescription;
  final IconData icon;
  final bool isAssignmentSample;

  const ProductSampleItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.priceLabel,
    required this.shortDescription,
    required this.fullDescription,
    required this.icon,
    this.isAssignmentSample = false,
  });
}
