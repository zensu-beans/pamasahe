import 'models.dart';

/// Statutory discount for students, senior citizens and PWD, in percent.
const int kDiscountPercent = 20;

/// Turns (mode, distance, passenger) into a fare using the rules in a pack.
///
/// Pure: no network, no clock. The caller passes [asOf], so results are
/// reproducible and testable.
class FareEngine {
  FareEngine(Iterable<FareRule> rules) : _rules = List.of(rules);

  final List<FareRule> _rules;

  /// The newest rule for [mode] that is already in force on [asOf].
  FareRule ruleFor(Mode mode, DateTime asOf) {
    FareRule? best;
    for (final r in _rules) {
      if (r.mode != mode || r.effectiveDate.isAfter(asOf)) continue;
      if (best == null || r.effectiveDate.isAfter(best.effectiveDate)) {
        best = r;
      }
    }
    if (best == null) throw NoFareRuleException(mode, asOf);
    return best;
  }

  FareEstimate estimate({
    required Mode mode,
    required int distanceMeters,
    required DateTime asOf,
    PassengerType passenger = PassengerType.regular,
  }) {
    if (distanceMeters <= 0) {
      throw ArgumentError.value(
        distanceMeters,
        'distanceMeters',
        'must be > 0',
      );
    }
    final rule = ruleFor(mode, asOf);

    if (!rule.regulated) {
      final low = rule.typicalLowCentavos;
      final high = rule.typicalHighCentavos;
      if (low == null || high == null) {
        throw StateError('Unregulated rule ${rule.id} has no typical range');
      }
      return FareEstimate(
        lowPeso: _toPeso(low),
        highPeso: _toPeso(high),
        lines: const [],
        ruleId: rule.id,
        effectiveDate: rule.effectiveDate,
        verifiedOn: rule.verifiedOn,
        confidence: Confidence.estimate,
        discountApplied: false,
      );
    }

    final extraMeters = distanceMeters > rule.baseMeters
        ? distanceMeters - rule.baseMeters
        : 0;
    // Round half up, in whole centavos.
    final extraCentavos = (extraMeters * rule.perKmCentavos + 500) ~/ 1000;
    final subtotal = rule.baseCentavos + extraCentavos;

    final discounted = passenger != PassengerType.regular;
    final discount = discounted ? (subtotal * kDiscountPercent + 50) ~/ 100 : 0;
    final total = subtotal - discount;
    final peso = _toPeso(total);

    return FareEstimate(
      lowPeso: peso,
      highPeso: peso,
      lines: [
        FareLine(LineKind.base, rule.baseCentavos),
        if (extraMeters > 0)
          FareLine(LineKind.distance, extraCentavos, meters: extraMeters),
        if (discounted) FareLine(LineKind.discount, -discount),
      ],
      ruleId: rule.id,
      effectiveDate: rule.effectiveDate,
      verifiedOn: rule.verifiedOn,
      confidence: rule.confidence,
      discountApplied: discounted,
    );
  }

  /// Nearest whole peso, halves rounded up.
  static int _toPeso(int centavos) => (centavos + 50) ~/ 100;
}
