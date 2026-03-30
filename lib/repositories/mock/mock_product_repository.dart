import '../../models/product.dart';
import '../../core/utils/search_utils.dart';
import '../product_repository.dart';

class MockProductRepository implements ProductRepository {
  static final List<Product> _products = [
    // === DAIRY ===
    const Product(id: 'milk-semi-2l', name: 'Semi-Skimmed Milk 2L', category: 'dairy', isOwnBrand: true, unit: 'litre', typicalWeight: 2000),
    const Product(id: 'milk-semi-2l-crav', name: 'Cravendale Semi-Skimmed Milk 2L', category: 'dairy', brand: 'Cravendale', unit: 'litre', typicalWeight: 2000),
    const Product(id: 'milk-whole-1l', name: 'Whole Milk 1L', category: 'dairy', isOwnBrand: true, unit: 'litre', typicalWeight: 1000),
    const Product(id: 'milk-oat-1l', name: 'Oat Milk 1L', category: 'dairy', isOwnBrand: true, unit: 'litre', typicalWeight: 1000, dietaryTags: ['vegan', 'dairy-free']),
    const Product(id: 'milk-oat-oatly', name: 'Oatly Barista Edition 1L', category: 'dairy', brand: 'Oatly', unit: 'litre', typicalWeight: 1000, dietaryTags: ['vegan', 'dairy-free']),
    const Product(id: 'butter-250g', name: 'Salted Butter 250g', category: 'dairy', isOwnBrand: true, unit: 'kg', typicalWeight: 250),
    const Product(id: 'butter-lurpak', name: 'Lurpak Slightly Salted Butter 250g', category: 'dairy', brand: 'Lurpak', unit: 'kg', typicalWeight: 250),
    const Product(id: 'cheese-cheddar-400g', name: 'Mature Cheddar 400g', category: 'dairy', isOwnBrand: true, unit: 'kg', typicalWeight: 400),
    const Product(id: 'cheese-cathedral', name: 'Cathedral City Mature Cheddar 350g', category: 'dairy', brand: 'Cathedral City', unit: 'kg', typicalWeight: 350),
    const Product(id: 'yoghurt-greek-500g', name: 'Greek Style Yoghurt 500g', category: 'dairy', isOwnBrand: true, unit: 'kg', typicalWeight: 500),
    const Product(id: 'yoghurt-fage', name: 'Fage Total 0% Greek Yoghurt 500g', category: 'dairy', brand: 'Fage', unit: 'kg', typicalWeight: 500),
    const Product(id: 'eggs-free-range-10', name: 'Free Range Eggs x10', category: 'dairy', isOwnBrand: true, unit: 'each'),
    const Product(id: 'cream-double-300ml', name: 'Double Cream 300ml', category: 'dairy', isOwnBrand: true, unit: 'litre', typicalWeight: 300),

    // === BAKERY ===
    const Product(id: 'bread-white-800g', name: 'White Bread 800g', category: 'bakery', isOwnBrand: true, unit: 'each'),
    const Product(id: 'bread-hovis-best', name: 'Hovis Best of Both 800g', category: 'bakery', brand: 'Hovis', unit: 'each'),
    const Product(id: 'bread-warburtons', name: 'Warburtons Toastie White 800g', category: 'bakery', brand: 'Warburtons', unit: 'each'),
    const Product(id: 'bread-wholemeal-800g', name: 'Wholemeal Bread 800g', category: 'bakery', isOwnBrand: true, unit: 'each'),
    const Product(id: 'rolls-white-6', name: 'White Bread Rolls x6', category: 'bakery', isOwnBrand: true, unit: 'each'),
    const Product(id: 'wraps-plain-8', name: 'Plain Tortilla Wraps x8', category: 'bakery', isOwnBrand: true, unit: 'each'),
    const Product(id: 'crumpets-6', name: 'Crumpets x6', category: 'bakery', isOwnBrand: true, unit: 'each'),
    const Product(id: 'croissants-4', name: 'All Butter Croissants x4', category: 'bakery', isOwnBrand: true, unit: 'each'),

    // === PRODUCE (Fruit & Veg) ===
    const Product(id: 'bananas-bunch', name: 'Bananas Bunch (5 pack)', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'apples-braeburn-6', name: 'Braeburn Apples x6', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'strawberries-400g', name: 'Strawberries 400g', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 400, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'blueberries-150g', name: 'Blueberries 150g', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 150, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'avocado-2', name: 'Ripe Avocados x2', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'tomatoes-cherry-300g', name: 'Cherry Tomatoes 300g', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 300, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'potatoes-white-2.5kg', name: 'White Potatoes 2.5kg', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 2500, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'onions-brown-1kg', name: 'Brown Onions 1kg', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'carrots-1kg', name: 'Carrots 1kg', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'broccoli-head', name: 'Broccoli Head', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'peppers-mixed-3', name: 'Mixed Peppers x3', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'cucumber-whole', name: 'Cucumber', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'lettuce-iceberg', name: 'Iceberg Lettuce', category: 'produce', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'mushrooms-250g', name: 'Chestnut Mushrooms 250g', category: 'produce', isOwnBrand: true, unit: 'kg', typicalWeight: 250, dietaryTags: ['vegan', 'gluten-free']),

    // === MEAT & FISH ===
    const Product(id: 'chicken-breast-1kg', name: 'Chicken Breast Fillets 1kg', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['halal', 'gluten-free']),
    const Product(id: 'chicken-thighs-1kg', name: 'Chicken Thigh Fillets 1kg', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['gluten-free']),
    const Product(id: 'mince-beef-500g', name: 'Beef Mince 20% Fat 500g', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 500, dietaryTags: ['gluten-free']),
    const Product(id: 'mince-beef-5-500g', name: 'Lean Beef Mince 5% Fat 500g', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 500, dietaryTags: ['gluten-free']),
    const Product(id: 'bacon-smoked-300g', name: 'Smoked Back Bacon 300g', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 300, dietaryTags: ['gluten-free']),
    const Product(id: 'sausages-pork-8', name: 'Pork Sausages x8', category: 'meat', isOwnBrand: true, unit: 'each'),
    const Product(id: 'salmon-fillets-2', name: 'Salmon Fillets x2', category: 'meat', isOwnBrand: true, unit: 'each', dietaryTags: ['gluten-free']),
    const Product(id: 'cod-fillets-2', name: 'Cod Fillets x2', category: 'meat', isOwnBrand: true, unit: 'each', dietaryTags: ['gluten-free']),
    const Product(id: 'prawns-king-150g', name: 'King Prawns 150g', category: 'meat', isOwnBrand: true, unit: 'kg', typicalWeight: 150, dietaryTags: ['gluten-free']),

    // === FROZEN ===
    const Product(id: 'fish-fingers-10', name: 'Fish Fingers x10', category: 'frozen', isOwnBrand: true, unit: 'each'),
    const Product(id: 'fish-fingers-birdseye', name: "Birds Eye Fish Fingers x10", category: 'frozen', brand: "Birds Eye", unit: 'each'),
    const Product(id: 'chips-oven-900g', name: 'Oven Chips 900g', category: 'frozen', isOwnBrand: true, unit: 'kg', typicalWeight: 900),
    const Product(id: 'chips-mccain', name: 'McCain Home Chips 900g', category: 'frozen', brand: 'McCain', unit: 'kg', typicalWeight: 900),
    const Product(id: 'peas-frozen-900g', name: 'Garden Peas 900g', category: 'frozen', isOwnBrand: true, unit: 'kg', typicalWeight: 900, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'pizza-margherita', name: 'Margherita Pizza', category: 'frozen', isOwnBrand: true, unit: 'each'),
    const Product(id: 'pizza-chicago-town', name: 'Chicago Town Stuffed Crust Pepperoni', category: 'frozen', brand: 'Chicago Town', unit: 'each'),
    const Product(id: 'ice-cream-vanilla-1l', name: 'Vanilla Ice Cream 1L', category: 'frozen', isOwnBrand: true, unit: 'litre', typicalWeight: 1000),
    const Product(id: 'ice-cream-bj', name: "Ben & Jerry's Cookie Dough 465ml", category: 'frozen', brand: "Ben & Jerry's", unit: 'litre', typicalWeight: 465),

    // === PANTRY / CUPBOARD ===
    const Product(id: 'pasta-penne-500g', name: 'Penne Pasta 500g', category: 'pantry', isOwnBrand: true, unit: 'kg', typicalWeight: 500, dietaryTags: ['vegan']),
    const Product(id: 'pasta-barilla', name: 'Barilla Penne Rigate 500g', category: 'pantry', brand: 'Barilla', unit: 'kg', typicalWeight: 500, dietaryTags: ['vegan']),
    const Product(id: 'rice-basmati-1kg', name: 'Basmati Rice 1kg', category: 'pantry', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'rice-tilda', name: 'Tilda Pure Basmati Rice 1kg', category: 'pantry', brand: 'Tilda', unit: 'kg', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'beans-baked-420g', name: 'Baked Beans 420g', category: 'pantry', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan']),
    const Product(id: 'beans-heinz', name: 'Heinz Beanz 415g', category: 'pantry', brand: 'Heinz', unit: 'each', dietaryTags: ['vegan']),
    const Product(id: 'tomatoes-chopped-400g', name: 'Chopped Tomatoes 400g', category: 'pantry', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'tuna-chunks-145g', name: 'Tuna Chunks in Brine 145g', category: 'pantry', isOwnBrand: true, unit: 'each', dietaryTags: ['gluten-free']),
    const Product(id: 'soup-tomato-400g', name: 'Cream of Tomato Soup 400g', category: 'pantry', isOwnBrand: true, unit: 'each'),
    const Product(id: 'soup-heinz-tomato', name: 'Heinz Cream of Tomato Soup 400g', category: 'pantry', brand: 'Heinz', unit: 'each'),
    const Product(id: 'cereal-cornflakes-500g', name: 'Cornflakes 500g', category: 'pantry', isOwnBrand: true, unit: 'each'),
    const Product(id: 'cereal-kelloggs-corn', name: "Kellogg's Corn Flakes 500g", category: 'pantry', brand: "Kellogg's", unit: 'each'),
    const Product(id: 'cereal-weetabix-24', name: 'Weetabix 24 Pack', category: 'pantry', brand: 'Weetabix', unit: 'each'),
    const Product(id: 'oil-olive-500ml', name: 'Olive Oil 500ml', category: 'pantry', isOwnBrand: true, unit: 'litre', typicalWeight: 500, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'ketchup-heinz', name: 'Heinz Tomato Ketchup 460g', category: 'pantry', brand: 'Heinz', unit: 'each'),
    const Product(id: 'mayo-hellmanns', name: "Hellmann's Real Mayonnaise 400g", category: 'pantry', brand: "Hellmann's", unit: 'each'),
    const Product(id: 'peanut-butter-340g', name: 'Peanut Butter Crunchy 340g', category: 'pantry', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'jam-strawberry-340g', name: 'Strawberry Jam 340g', category: 'pantry', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan']),
    const Product(id: 'sugar-granulated-1kg', name: 'Granulated Sugar 1kg', category: 'pantry', isOwnBrand: true, unit: 'kg', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'flour-plain-1.5kg', name: 'Plain Flour 1.5kg', category: 'pantry', isOwnBrand: true, unit: 'kg', typicalWeight: 1500, dietaryTags: ['vegan']),

    // === DRINKS ===
    const Product(id: 'tea-pg-tips-80', name: 'PG Tips 80 Tea Bags', category: 'drinks', brand: 'PG Tips', unit: 'each'),
    const Product(id: 'tea-yorkshire-80', name: 'Yorkshire Tea 80 Tea Bags', category: 'drinks', brand: 'Yorkshire Tea', unit: 'each'),
    const Product(id: 'coffee-nescafe-200g', name: 'Nescafe Original 200g', category: 'drinks', brand: 'Nescafe', unit: 'each'),
    const Product(id: 'coffee-instant-200g', name: 'Instant Coffee 200g', category: 'drinks', isOwnBrand: true, unit: 'each'),
    const Product(id: 'juice-orange-1l', name: 'Orange Juice 1L', category: 'drinks', isOwnBrand: true, unit: 'litre', typicalWeight: 1000, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'juice-tropicana', name: 'Tropicana Original Orange 950ml', category: 'drinks', brand: 'Tropicana', unit: 'litre', typicalWeight: 950, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'coke-2l', name: 'Coca-Cola 2L', category: 'drinks', brand: 'Coca-Cola', unit: 'litre', typicalWeight: 2000),
    const Product(id: 'coke-zero-2l', name: 'Coca-Cola Zero Sugar 2L', category: 'drinks', brand: 'Coca-Cola', unit: 'litre', typicalWeight: 2000),
    const Product(id: 'water-still-6x1.5l', name: 'Still Water 6x1.5L', category: 'drinks', isOwnBrand: true, unit: 'litre'),
    const Product(id: 'squash-robinsons-1l', name: 'Robinsons Orange Squash 1L', category: 'drinks', brand: 'Robinsons', unit: 'litre', typicalWeight: 1000),

    // === SNACKS ===
    const Product(id: 'crisps-walkers-6', name: 'Walkers Ready Salted 6 Pack', category: 'snacks', brand: 'Walkers', unit: 'each'),
    const Product(id: 'crisps-own-6', name: 'Ready Salted Crisps 6 Pack', category: 'snacks', isOwnBrand: true, unit: 'each'),
    const Product(id: 'chocolate-dairy-milk', name: 'Cadbury Dairy Milk 110g', category: 'snacks', brand: 'Cadbury', unit: 'each'),
    const Product(id: 'chocolate-own-100g', name: 'Milk Chocolate Bar 100g', category: 'snacks', isOwnBrand: true, unit: 'each'),
    const Product(id: 'biscuits-digestive', name: 'McVities Digestives 400g', category: 'snacks', brand: "McVitie's", unit: 'each'),
    const Product(id: 'biscuits-own-400g', name: 'Digestive Biscuits 400g', category: 'snacks', isOwnBrand: true, unit: 'each'),
    const Product(id: 'nuts-mixed-200g', name: 'Mixed Nuts 200g', category: 'snacks', isOwnBrand: true, unit: 'kg', typicalWeight: 200, dietaryTags: ['vegan', 'gluten-free']),
    const Product(id: 'popcorn-sweet-100g', name: 'Sweet Popcorn 100g', category: 'snacks', isOwnBrand: true, unit: 'each', dietaryTags: ['vegan']),

    // === HOUSEHOLD ===
    const Product(id: 'toilet-roll-9', name: 'Toilet Roll 9 Pack', category: 'household', isOwnBrand: true, unit: 'each'),
    const Product(id: 'toilet-roll-andrex', name: 'Andrex Classic Clean 9 Roll', category: 'household', brand: 'Andrex', unit: 'each'),
    const Product(id: 'kitchen-roll-2', name: 'Kitchen Roll 2 Pack', category: 'household', isOwnBrand: true, unit: 'each'),
    const Product(id: 'washing-liquid-1.5l', name: 'Washing Up Liquid 1.5L', category: 'household', isOwnBrand: true, unit: 'litre', typicalWeight: 1500),
    const Product(id: 'washing-liquid-fairy', name: 'Fairy Original Washing Up Liquid 1.35L', category: 'household', brand: 'Fairy', unit: 'litre', typicalWeight: 1350),
    const Product(id: 'laundry-pods-30', name: 'Laundry Capsules 30 Wash', category: 'household', isOwnBrand: true, unit: 'each'),
    const Product(id: 'laundry-persil-30', name: 'Persil Non-Bio Capsules 30 Wash', category: 'household', brand: 'Persil', unit: 'each'),
    const Product(id: 'bin-bags-30', name: 'Bin Bags x30', category: 'household', isOwnBrand: true, unit: 'each'),
    const Product(id: 'cling-film-30m', name: 'Cling Film 30m', category: 'household', isOwnBrand: true, unit: 'each'),
    const Product(id: 'foil-10m', name: 'Aluminium Foil 10m', category: 'household', isOwnBrand: true, unit: 'each'),

    // === BABY ===
    const Product(id: 'nappies-size4-40', name: 'Nappies Size 4 x40', category: 'baby', isOwnBrand: true, unit: 'each'),
    const Product(id: 'nappies-pampers-40', name: 'Pampers Baby-Dry Size 4 x40', category: 'baby', brand: 'Pampers', unit: 'each'),
    const Product(id: 'baby-wipes-64', name: 'Baby Wipes x64', category: 'baby', isOwnBrand: true, unit: 'each'),
    const Product(id: 'baby-food-stage1', name: 'Baby Food Stage 1 Banana 120g', category: 'baby', isOwnBrand: true, unit: 'each'),

    // === READY MEALS ===
    const Product(id: 'ready-lasagne', name: 'Lasagne Ready Meal 400g', category: 'ready meals', isOwnBrand: true, unit: 'each'),
    const Product(id: 'ready-curry-chicken', name: 'Chicken Tikka Masala with Rice 450g', category: 'ready meals', isOwnBrand: true, unit: 'each'),
    const Product(id: 'ready-mac-cheese', name: 'Macaroni Cheese 400g', category: 'ready meals', isOwnBrand: true, unit: 'each'),
    const Product(id: 'soup-fresh-600ml', name: 'Fresh Tomato & Basil Soup 600ml', category: 'ready meals', isOwnBrand: true, unit: 'each'),
    const Product(id: 'sandwich-blt', name: 'BLT Sandwich', category: 'ready meals', isOwnBrand: true, unit: 'each'),

    // === PERSONAL CARE ===
    const Product(id: 'toothpaste-colgate', name: 'Colgate Max White 75ml', category: 'personal care', brand: 'Colgate', unit: 'each'),
    const Product(id: 'shampoo-head-shoulders', name: 'Head & Shoulders 400ml', category: 'personal care', brand: 'Head & Shoulders', unit: 'each'),
    const Product(id: 'deodorant-sure-250ml', name: 'Sure Anti-Perspirant 250ml', category: 'personal care', brand: 'Sure', unit: 'each'),
    const Product(id: 'soap-dove-100g', name: 'Dove Beauty Bar 100g', category: 'personal care', brand: 'Dove', unit: 'each'),
  ];

  @override
  List<Product> getAllProducts() => List.unmodifiable(_products);

  @override
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Product> searchProducts(String query) {
    if (query.trim().isEmpty) return [];
    return SearchUtils.fuzzySearch(
      query,
      _products,
      (p) => '${p.name} ${p.brand ?? ''} ${p.category}',
      threshold: 0.25,
      maxResults: 30,
    );
  }

  @override
  List<Product> getProductsByCategory(String category) {
    return _products.where((p) => p.category == category).toList();
  }

  @override
  List<Product> getProductsByDietaryTag(String tag) {
    return _products.where((p) => p.dietaryTags.contains(tag)).toList();
  }

  @override
  List<String> getCategories() {
    return _products.map((p) => p.category).toSet().toList()..sort();
  }
}
