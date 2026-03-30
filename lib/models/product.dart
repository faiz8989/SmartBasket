class Product {
  final String id;
  final String name;
  final String category;
  final String? brand;
  final String? barcode;
  final String? imageUrl;
  final bool isOwnBrand;
  final List<String> dietaryTags;
  final String unit;
  final double? typicalWeight;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.brand,
    this.barcode,
    this.imageUrl,
    this.isOwnBrand = false,
    this.dietaryTags = const [],
    this.unit = 'each',
    this.typicalWeight,
  });

  String get displayBrand => brand ?? 'Own Brand';

  String get searchText => '$name ${brand ?? ''} $category'.toLowerCase();

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? brand,
    String? barcode,
    String? imageUrl,
    bool? isOwnBrand,
    List<String>? dietaryTags,
    String? unit,
    double? typicalWeight,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      isOwnBrand: isOwnBrand ?? this.isOwnBrand,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      unit: unit ?? this.unit,
      typicalWeight: typicalWeight ?? this.typicalWeight,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Product && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
