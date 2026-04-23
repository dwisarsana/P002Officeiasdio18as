class OfficeStyle {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  const OfficeStyle({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}

const List<OfficeStyle> mockOfficeStyles = [
  OfficeStyle(
    id: 'modern_corporate',
    name: 'Modern Corporate',
    description: 'Sleek ergonomic furniture, glass partitions, and clean professional lines.',
    imageUrl: 'assets/images/Modern_Corporate.jpeg',
  ),
  OfficeStyle(
    id: 'minimalist_workspace',
    name: 'Minimalist Workspace',
    description: 'Uncluttered desks, neutral tones, and highly focused environment.',
    imageUrl: 'assets/images/Minimalist_Workspace.jpeg',
  ),
  OfficeStyle(
    id: 'nordic_office',
    name: 'Nordic Office',
    description: 'Light oak desks, functional simplicity, and cozy professional warmth.',
    imageUrl: 'assets/images/Nordic_Office.jpeg',
  ),
  OfficeStyle(
    id: 'executive_suite',
    name: 'Executive Suite',
    description: 'Mahogany finishes, leather seating, and premium corporate luxury.',
    imageUrl: 'assets/images/Executive_Suite.jpeg',
  ),
  OfficeStyle(
    id: 'industrial_loft',
    name: 'Industrial Loft',
    description: 'Exposed brick, metal accents, and open-plan collaborative space.',
    imageUrl: 'assets/images/Industrial_Loft.jpeg',
  ),
  OfficeStyle(
    id: 'biophilic_office',
    name: 'Biophilic Office',
    description: 'Abundant indoor plants, natural light, and wellbeing-focused design.',
    imageUrl: 'assets/images/Biophilic_Office.jpeg',
  ),
  OfficeStyle(
    id: 'creative_studio',
    name: 'Creative Studio',
    description: 'Vibrant colors, flexible seating, and inspiring brainstorming zones.',
    imageUrl: 'assets/images/Creative_Studio.jpeg',
  ),
  OfficeStyle(
    id: 'classic_professional',
    name: 'Classic Professional',
    description: 'Traditional wood paneling, structured layout, and timeless authority.',
    imageUrl: 'assets/images/Classic_Professional.jpeg',
  ),
  OfficeStyle(
    id: 'japandi_office',
    name: 'Japandi Office',
    description: 'Harmonious blend of Japanese calm and Scandinavian functionalism.',
    imageUrl: 'assets/images/Japandi_Office.jpeg',
  ),
];
