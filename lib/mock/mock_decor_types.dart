import 'package:flutter/material.dart';

class DecorType {
  final String id;
  final String name;
  final Color baseColor;

  const DecorType({
    required this.id,
    required this.name,
    required this.baseColor,
  });
}

// Legacy alias
typedef WaterType = DecorType;

const List<DecorType> mockDecorTypes = [
  DecorType(
    id: 'warm_neutral',
    name: 'Warm Neutral',
    baseColor: Color(0xFFF5E6D3), // Warm beige/ivory
  ),
  DecorType(
    id: 'cool_serenity',
    name: 'Cool Serenity',
    baseColor: Color(0xFFD4E8F0), // Soft blue-gray
  ),
  DecorType(
    id: 'earth_wood',
    name: 'Earth & Wood',
    baseColor: Color(0xFF8B6914), // Warm brown
  ),
  DecorType(
    id: 'jewel_tones',
    name: 'Jewel Tones',
    baseColor: Color(0xFF6B3FA0), // Deep purple
  ),
];

// Legacy alias
const List<DecorType> mockWaterTypes = mockDecorTypes;
