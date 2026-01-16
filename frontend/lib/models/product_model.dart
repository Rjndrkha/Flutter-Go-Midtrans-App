class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['ID'],
      name: json['name'],
      description: json['description'],

      price: (json['price'] as num).toDouble(),
      image: json['image'] ?? '',

      category: json['category'] != null
          ? json['category']['name']
          : 'Uncategorized',
    );
  }
}
