import '../../core/constants/supermarkets.dart';
import '../../models/deal.dart';
import '../deal_repository.dart';

class MockDealRepository implements DealRepository {
  static final _now = DateTime.now();
  static final _weekFromNow = _now.add(const Duration(days: 7));
  static final _twoWeeksFromNow = _now.add(const Duration(days: 14));

  static final List<Deal> _deals = [
    Deal(
      id: 'deal-1',
      productId: 'chicken-breast-1kg',
      productName: 'Chicken Breast Fillets 1kg',
      supermarket: Supermarket.tesco,
      type: DealType.clubcard,
      description: 'Clubcard Price: \u00A34.50 (was \u00A35.50)',
      originalPrice: 5.50,
      dealPrice: 4.50,
      startDate: _now.subtract(const Duration(days: 2)),
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-2',
      productId: 'cheese-cathedral',
      productName: 'Cathedral City Mature Cheddar 350g',
      supermarket: Supermarket.asda,
      type: DealType.priceDrop,
      description: 'Rollback: \u00A32.75 (was \u00A33.25)',
      originalPrice: 3.25,
      dealPrice: 2.75,
      startDate: _now.subtract(const Duration(days: 1)),
      endDate: _twoWeeksFromNow,
    ),
    Deal(
      id: 'deal-3',
      productId: 'coke-2l',
      productName: 'Coca-Cola 2L',
      supermarket: Supermarket.asda,
      type: DealType.multibuy,
      description: '2 for \u00A33.50 (normally \u00A31.99 each)',
      originalPrice: 1.99,
      dealPrice: 1.75,
      startDate: _now.subtract(const Duration(days: 3)),
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-4',
      productId: 'ice-cream-bj',
      productName: "Ben & Jerry's Cookie Dough 465ml",
      supermarket: Supermarket.sainsburys,
      type: DealType.priceDrop,
      description: 'Nectar Price: \u00A33.50 (was \u00A34.50)',
      originalPrice: 4.50,
      dealPrice: 3.50,
      startDate: _now.subtract(const Duration(days: 1)),
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-5',
      productId: 'laundry-persil-30',
      productName: 'Persil Non-Bio Capsules 30 Wash',
      supermarket: Supermarket.tesco,
      type: DealType.clubcard,
      description: 'Clubcard Price: \u00A35.50 (was \u00A37.50)',
      originalPrice: 7.50,
      dealPrice: 5.50,
      startDate: _now.subtract(const Duration(days: 5)),
      endDate: _twoWeeksFromNow,
    ),
    Deal(
      id: 'deal-6',
      productId: 'cereal-weetabix-24',
      productName: 'Weetabix 24 Pack',
      supermarket: Supermarket.asda,
      type: DealType.priceDrop,
      description: 'Rollback: \u00A32.50 (was \u00A32.85)',
      originalPrice: 2.85,
      dealPrice: 2.50,
      startDate: _now,
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-7',
      productId: 'salmon-fillets-2',
      productName: 'Salmon Fillets x2',
      supermarket: Supermarket.morrisons,
      type: DealType.priceDrop,
      description: 'Price Drop: \u00A33.50 (was \u00A34.00)',
      originalPrice: 4.00,
      dealPrice: 3.50,
      startDate: _now.subtract(const Duration(days: 1)),
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-8',
      productId: 'bananas-bunch',
      productName: 'Bananas Bunch (5 pack)',
      supermarket: Supermarket.lidl,
      type: DealType.priceDrop,
      description: 'This Week: \u00A30.59 (was \u00A30.69)',
      originalPrice: 0.69,
      dealPrice: 0.59,
      startDate: _now,
      endDate: _weekFromNow,
    ),
    Deal(
      id: 'deal-9',
      productId: 'bread-white-800g',
      productName: 'White Bread 800g',
      supermarket: Supermarket.sainsburys,
      type: DealType.priceDrop,
      description: 'Was \u00A30.65 now \u00A30.60',
      originalPrice: 0.65,
      dealPrice: 0.60,
      startDate: _now.subtract(const Duration(days: 7)),
      endDate: _weekFromNow,
      isGenuineSaving: false,
      warningMessage: 'Only 8% off - price was lower at Aldi (\u00A30.44) before this promotion started.',
    ),
    Deal(
      id: 'deal-10',
      productId: 'pizza-chicago-town',
      productName: 'Chicago Town Stuffed Crust Pepperoni',
      supermarket: Supermarket.tesco,
      type: DealType.multibuy,
      description: '2 for \u00A34.00',
      originalPrice: 2.50,
      dealPrice: 2.00,
      startDate: _now,
      endDate: _twoWeeksFromNow,
    ),
    Deal(
      id: 'deal-11',
      productId: 'strawberries-400g',
      productName: 'Strawberries 400g',
      supermarket: Supermarket.aldi,
      type: DealType.priceDrop,
      description: 'Super Weekend: \u00A31.49 (was \u00A31.79)',
      originalPrice: 1.79,
      dealPrice: 1.49,
      startDate: _now,
      endDate: _now.add(const Duration(days: 3)),
    ),
    Deal(
      id: 'deal-12',
      productId: 'coffee-nescafe-200g',
      productName: 'Nescafe Original 200g',
      supermarket: Supermarket.morrisons,
      type: DealType.priceDrop,
      description: 'More Card Price: \u00A34.50 (was \u00A35.45)',
      originalPrice: 5.45,
      dealPrice: 4.50,
      startDate: _now.subtract(const Duration(days: 2)),
      endDate: _twoWeeksFromNow,
    ),
  ];

  @override
  List<Deal> getAllDeals() => List.unmodifiable(_deals);

  @override
  List<Deal> getDealsByStore(Supermarket supermarket) {
    return _deals.where((d) => d.supermarket == supermarket).toList();
  }

  @override
  List<Deal> getDealsForProduct(String productId) {
    return _deals.where((d) => d.productId == productId).toList();
  }

  @override
  List<Deal> getActiveDeals() {
    return _deals.where((d) => d.isActive).toList();
  }
}
