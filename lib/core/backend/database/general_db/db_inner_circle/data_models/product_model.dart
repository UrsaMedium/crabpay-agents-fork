class Product {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final double adPrice;
  final String descriptionRu;
  final String descriptionEng;
  final String shortDescriptionRu;
  final String shortDescriptionEng;

  Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.adPrice,
    required this.descriptionRu,
    required this.descriptionEng,
    required this.shortDescriptionRu,
    required this.shortDescriptionEng,
  });

  factory Product.intial() => Product(
    id: '',
    name: '',
    imageUrl: '',
    category: '',
    adPrice: 0.0,
    descriptionRu: '',
    descriptionEng: '',
    shortDescriptionRu: '',
    shortDescriptionEng: '',
  );
}
