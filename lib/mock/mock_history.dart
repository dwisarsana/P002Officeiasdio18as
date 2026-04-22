// Mock history data structure

final List<Map<String, dynamic>> mockHistoryItems = [
  {
    'id': 'hist_001',
    'bathroom_style': 'Modern Spa',
    'decor_type': 'Warm Neutral',
    'lighting_mode': 'Golden Hour',
    'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    'imageUrl': 'assets/images/Modern_Spa.jpeg',
  },
  {
    'id': 'hist_002',
    'bathroom_style': 'Japanese Onsen',
    'decor_type': 'Cool Serenity',
    'lighting_mode': 'Morning Light',
    'timestamp': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    'imageUrl': 'assets/images/Japanese_Onsen.jpeg',
  },
  {
    'id': 'hist_003',
    'bathroom_style': 'Marble Luxury',
    'decor_type': 'Jewel Tones',
    'lighting_mode': 'Ambient Evening',
    'timestamp': DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
    'imageUrl': 'assets/images/Marble_Luxury.jpeg',
  },
];
