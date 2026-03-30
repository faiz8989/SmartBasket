import 'product.dart';

enum SubstitutionReason {
  ownBrandAlternative,
  betterValueSize,
  cheaperBrand,
  healthierOption,
}

class Substitution {
  final Product original;
  final Product alternative;
  final double savingsAmount;
  final double savingsPercent;
  final SubstitutionReason reason;
  final String explanation;

  const Substitution({
    required this.original,
    required this.alternative,
    required this.savingsAmount,
    required this.savingsPercent,
    required this.reason,
    required this.explanation,
  });

  String get reasonLabel {
    switch (reason) {
      case SubstitutionReason.ownBrandAlternative:
        return 'Own brand swap';
      case SubstitutionReason.betterValueSize:
        return 'Better value size';
      case SubstitutionReason.cheaperBrand:
        return 'Cheaper brand';
      case SubstitutionReason.healthierOption:
        return 'Healthier option';
    }
  }
}
