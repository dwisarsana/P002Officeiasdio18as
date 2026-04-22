class BathroomStyle {
  final String id;
  final String name;
  final String description;
  final String imageUrl;

  const BathroomStyle({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });
}

const List<BathroomStyle> mockBathroomStyles = [
  BathroomStyle(
    id: 'modern_spa',
    name: 'Modern Spa',
    description: 'Crisp white marble, floating vanity, and serene minimalism.',
    imageUrl: 'assets/images/Modern_Spa.jpeg',
  ),
  BathroomStyle(
    id: 'japanese_onsen',
    name: 'Japanese Onsen',
    description: 'Natural hinoki wood, stone soaking tub, and zen stillness.',
    imageUrl: 'assets/images/Japanese_Onsen.jpeg',
  ),
  BathroomStyle(
    id: 'nordic_retreat',
    name: 'Nordic Retreat',
    description: 'Light oak, matte fixtures, and hygge warmth in every detail.',
    imageUrl: 'assets/images/Nordic_Retreat.jpeg',
  ),
  BathroomStyle(
    id: 'marble_luxury',
    name: 'Marble Luxury',
    description: 'Carrara marble, gold fixtures, and opulent five-star elegance.',
    imageUrl: 'assets/images/Marble_Luxury.jpeg',
  ),
  BathroomStyle(
    id: 'industrial_edge',
    name: 'Industrial Edge',
    description: 'Concrete walls, matte black hardware, and raw urban character.',
    imageUrl: 'assets/images/Industrial_Edge.jpeg',
  ),
  BathroomStyle(
    id: 'tropical_oasis',
    name: 'Tropical Oasis',
    description: 'Natural stone, lush plants, and an open resort-style sanctuary.',
    imageUrl: 'assets/images/Tropical_Oasis.jpeg',
  ),
  BathroomStyle(
    id: 'bohemian_luxe',
    name: 'Bohemian Luxe',
    description: 'Eclectic textures, warm artisan details, and lived-in charm.',
    imageUrl: 'assets/images/Bohemian_Luxe.jpeg',
  ),
  BathroomStyle(
    id: 'french_boudoir',
    name: 'French Boudoir',
    description: 'Romantic vintage elegance with ornate details and classic luxury.',
    imageUrl: 'assets/images/French_Boudoir.jpeg',
  ),
  BathroomStyle(
    id: 'japandi_zen',
    name: 'Japandi Zen',
    description: 'Perfect fusion of Japanese minimalism and Scandinavian warmth.',
    imageUrl: 'assets/images/Japandi_Zen.jpeg',
  ),
];
